#!/usr/bin/env bash
#
# remote.sh — command router for controlling this Mac remotely.
#
# Meant to be invoked over SSH (e.g. from an iOS Shortcut's "Run Script Over
# SSH" action) — NOT intended to be run interactively at a local terminal.
# Usage: bash remote.sh <command> [args...]
#
# Pure bash + macOS built-in tools only. No eval, no user input handed
# directly to a shell interpreter — every argument is passed as a quoted
# positional parameter.

# Resolve paths relative to this script's own location (not the caller's
# cwd), since an SSH session's working directory isn't guaranteed.
REMOTE_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REMOTE_SCRIPTS_DIR="$REMOTE_SCRIPT_DIR/remote-scripts"
mkdir -p "$REMOTE_SCRIPTS_DIR"

usage() {
  cat <<'EOF'
Usage: bash remote.sh <command> [args...]

Commands:
  status                  Print uptime, battery %, and free disk space on /
  processes <term>        List running processes matching <term> (case-insensitive)
  run <script> [args...]  Run <script> from ./remote-scripts/
  read-file <path>        Print the contents of <path>
  list [dir]              List contents of <dir> (defaults to $HOME)
  kill <name>             Kill processes matching <name>
  wake-screen             Briefly wake the display
EOF
}

cmd_status() {
  echo "== Uptime =="
  uptime

  echo
  echo "== Battery =="
  local batt
  batt="$(pmset -g batt 2>/dev/null | grep -Eo '[0-9]+%' | head -n1)"
  if [[ -n "$batt" ]]; then
    echo "$batt"
  else
    echo "Battery info unavailable (desktop Mac without a battery?)"
  fi

  echo
  echo "== Disk free (/) =="
  df -h / | awk 'NR==1 || NR==2'
}

cmd_processes() {
  local term="$1"
  if [[ -z "$term" ]]; then
    echo "Error: 'processes' requires a search term. Usage: processes <term>" >&2
    return 1
  fi
  local matches
  matches="$(pgrep -fli -- "$term")"
  if [[ -n "$matches" ]]; then
    echo "$matches"
  else
    echo "No processes matching '$term'."
  fi
}

cmd_run() {
  local script="$1"
  if [[ -z "$script" ]]; then
    echo "Error: 'run' requires a script name. Usage: run <script> [args...]" >&2
    return 1
  fi
  shift
  if [[ "$script" == */* || "$script" == ..* ]]; then
    echo "Error: script name must be a bare filename (no '/' or '..') — place scripts directly in remote-scripts/." >&2
    return 1
  fi
  local target="$REMOTE_SCRIPTS_DIR/$script"
  if [[ -f "$target" ]]; then
    bash "$target" "$@"
  else
    echo "Error: script '$script' not found in $REMOTE_SCRIPTS_DIR" >&2
    return 1
  fi
}

cmd_read_file() {
  local path="$1"
  if [[ -z "$path" ]]; then
    echo "Error: 'read-file' requires a path. Usage: read-file <path>" >&2
    return 1
  fi
  if [[ -f "$path" && -r "$path" ]]; then
    cat -- "$path"
  else
    echo "Error: '$path' does not exist or is not readable." >&2
    return 1
  fi
}

cmd_list() {
  local dir="${1:-$HOME}"
  if [[ -d "$dir" ]]; then
    ls -la -- "$dir"
  else
    echo "Error: '$dir' is not a directory." >&2
    return 1
  fi
}

cmd_kill() {
  local name="$1"
  if [[ -z "$name" ]]; then
    echo "Error: 'kill' requires a process name. Usage: kill <name>" >&2
    return 1
  fi
  if pkill -f -- "$name"; then
    echo "Killed process(es) matching '$name'."
  else
    echo "No processes matching '$name' were found."
  fi
}

cmd_wake_screen() {
  # Briefly assert user activity so the display wakes, then let it go.
  caffeinate -u -t 5 >/dev/null 2>&1 &
  disown
  echo "Display wake triggered."
}

main() {
  local command="${1:-}"
  if [[ -z "$command" ]]; then
    usage
    return 1
  fi
  shift

  case "$command" in
    status) cmd_status ;;
    processes) cmd_processes "$@" ;;
    run) cmd_run "$@" ;;
    read-file) cmd_read_file "$@" ;;
    list) cmd_list "$@" ;;
    kill) cmd_kill "$@" ;;
    wake-screen) cmd_wake_screen ;;
    *)
      echo "Error: unknown command '$command'" >&2
      usage
      return 1
      ;;
  esac
}

main "$@"
