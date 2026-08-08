# MacPhone - Currently in development

A tool to use your mac through your Iphone

<!-- Project overview: trigger Mac commands from an iPhone via SSH over Tailscale, with prereqs (Tailscale, SSH) -->

## What this is

**mac-iphone-remote** lets your iPhone trigger commands on your Mac —
checking status, finding/killing a process, reading a file, listing a
folder, running your own saved script, or waking the display — from a
Home Screen icon or Siri phrase. It works over SSH, tunneled through
Tailscale so it works from anywhere, not just your home Wi-Fi. The
iPhone side is built entirely with the built-in Shortcuts app (no
third-party app to install); the Mac side is a single dependency-free
bash script. For full remote-desktop control instead of one-off
commands, there's also an optional screen-sharing path (macOS Screen
Sharing + a VNC client like RealVNC Viewer) over the same Tailscale
connection.

## Typical workflow

Once everything's set up, using it day-to-day looks like this:

1. **Tap a Shortcut icon** on your iPhone's Home Screen (or say its Siri
   phrase) — e.g. "Mac Status" or "Find Process".
2. If the Shortcut needs input (a search term, a file path, a script
   name), it **asks for it** first.
3. The Shortcut's **"Run Script Over SSH" action connects over
   Tailscale** to the Mac and runs the command through `mac/remote.sh`.
4. `remote.sh` **dispatches to the matching command handler** on the
   Mac (status, processes, run, read-file, list, kill, or wake-screen).
5. The command's **output is sent back over the same SSH connection**
   and shown on the iPhone via the "Show Result" step.

```
iPhone Shortcut  →  SSH over Tailscale  →  mac/remote.sh <command>  →  result shown on iPhone
```

No polling, no background service — each run is a single SSH
connection that opens, executes one command, and closes.

## Prerequisites

- A Mac and an iPhone, both signed into the same Tailscale account.
- SSH Remote Login enabled on the Mac (System Settings → General →
  Sharing → Remote Login).
- No other software required — everything on the Mac side is plain bash
  using tools that already ship with macOS.

## Quick start

Work through these in order — each one builds on the last:

1. **[docs/tailscale-setup.md](docs/tailscale-setup.md)** — install
   Tailscale on both devices and find your Mac's Tailscale
   hostname/IP.
2. **[docs/ssh-key-setup.md](docs/ssh-key-setup.md)** — generate an SSH
   key in Shortcuts and register it on the Mac by running
   `mac/setup-ssh.sh`.
3. **[ios-shortcuts/shortcuts-config.md](ios-shortcuts/shortcuts-config.md)**
   — build the actual Shortcuts (Mac Status, Find Process, Kill Process,
   Read File, List Directory, Run Saved Script, Wake Screen) using the
   shared connection template.

Once that's done, see
**[docs/commands-reference.md](docs/commands-reference.md)** for the
full list of what `mac/remote.sh` can do, and drop your own scripts in
`mac/remote-scripts/` (see its
[README](mac/remote-scripts/README.md)) to extend it further.

Optional: instead of (or alongside) the command router, you can enable
macOS Screen Sharing on the Mac and connect from the iPhone with a VNC
client such as RealVNC Viewer over Tailscale for full remote-desktop
access.

## Project layout

```
mac/                    Mac-side command router + setup helper
  remote.sh              invoked over SSH, dispatches commands
  setup-ssh.sh            one-time local helper to register the iPhone's SSH key
  remote-scripts/          drop your own .sh scripts here
ios-shortcuts/            how to build each iPhone Shortcut
docs/                    step-by-step setup guides + command reference
```
