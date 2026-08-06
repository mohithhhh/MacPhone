<!-- List of supported remote.sh commands -->

# Commands Reference

All commands are invoked as:

```
bash ~/remote.sh <command> [args]
```

either directly over SSH, or via `mac/remote.sh run <script>` for your
own custom scripts.

| Command | Arguments | Description | Example output |
|---|---|---|---|
| `status` | none | Prints uptime, battery percentage, and free disk space on `/`. | `== Uptime ==`<br>`23:35  up 92 days, 3:57, 1 user, load averages: 1.42 1.76 1.98`<br>`== Battery ==`<br>`87%`<br>`== Disk free (/) ==`<br>`Filesystem   Size  Used Avail Capacity ... Mounted on`<br>`/dev/disk3s1s1  228Gi 11Gi  4.7Gi   71%   ...  /` |
| `processes <term>` | `<term>` — text to search for, case-insensitive | Lists running processes whose command line matches `<term>`. | `1234 S+   /Applications/Notes.app/Contents/MacOS/Notes`<br>or `No processes matching 'notes'.` if nothing matches |
| `run <script> [args...]` | `<script>` — filename inside `mac/remote-scripts/` (any path component is stripped); optional `args` are passed through to the script | Runs a script you've placed in `mac/remote-scripts/`. | Whatever the script itself prints, or `Error: script 'foo.sh' not found in .../remote-scripts` |
| `read-file <path>` | `<path>` — absolute or `~`-relative file path | Prints the file's contents. | The file's contents, or `Error: '/some/path' does not exist or is not readable.` |
| `list [dir]` | `<dir>` — optional; defaults to `$HOME` if omitted | Runs `ls -la` on the given directory. | `total 848`<br>`drwxr-x---+  69 you  staff  2208 ... .`<br>`drwxr-xr-x    5 root admin   160 ... ..`<br>... |
| `kill <name>` | `<name>` — text to match against running processes | Force-quits any process matching `<name>` (`pkill -f`). | `Killed process(es) matching 'notes'.` or `No processes matching 'notes' were found.` |
| `wake-screen` | none | Briefly wakes the Mac's display via `caffeinate`. | `Display wake triggered.` |
| *(no command / unknown command)* | — | Prints full usage. | `Usage: bash remote.sh <command> [args...]` followed by the command list |

## Notes

- Every command fails with a clear one-line error message on bad input
  (missing argument, file not found, unreadable path, etc.) — never a
  raw stack trace.
- `run` only ever looks inside `mac/remote-scripts/`; any path component
  you pass (e.g. `../etc/passwd` or `sub/dir/x.sh`) is stripped down to
  a bare filename first, so it can't be used to reach files elsewhere.
- These same commands are wired up as pre-built Shortcuts — see
  [../ios-shortcuts/shortcuts-config.md](../ios-shortcuts/shortcuts-config.md).
