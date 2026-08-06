<!-- Documents each iOS Shortcut's name and the SSH command it runs -->

# iOS Shortcuts Config

This file documents every Shortcut used to control the Mac from an iPhone.
Shortcuts are built by hand in the Shortcuts app — there's nothing to
install here, just steps to follow while you build each one.

## Prerequisites

- Tailscale is installed and connected on both the iPhone and the Mac.
- The iPhone's SSH public key has already been added to the Mac via
  `mac/setup-ssh.sh` (see `docs/ssh-key-setup.md`).
- You have the Mac's username and its Tailscale hostname (or IP) written
  down — `mac/setup-ssh.sh` prints both at the end of setup.

## Shortcut Template

Every Shortcut below is a single **"Run Script Over SSH"** action
configured the same way. Build one, get the connection fields right once,
then duplicate it for the rest and only change the **Command** field.

| Field | Value |
|---|---|
| Action | Run Script Over SSH |
| Host | `<tailscale-hostname>` — placeholder, replace with your Mac's actual Tailscale hostname or IP |
| Port | `22` |
| User | `<mac-username>` — placeholder, replace with your Mac's actual username |
| Authentication | SSH Key |
| Output | Show Result (default) — displays the command's output on screen after it runs |

Notes:

- If you haven't used "SSH Key" authentication in Shortcuts before, the
  action will offer to generate a key pair the first time you select it
  (also reachable under Settings app → Shortcuts → Advanced → SSH Keys).
  That key's **public** half is what you paste into `mac/setup-ssh.sh`.
- Only the **Command** field differs between the Shortcuts documented
  below — Host, Port, User, Authentication, and Output stay the same.
- Easiest way to build these: create "Mac Status" first (no inputs, so
  it's the simplest), get Host/Port/User/Authentication right, then
  duplicate it for each other Shortcut and swap in the actions listed.

---

## Shortcuts

### Mac Status

- **Command:** `bash ~/remote.sh status`
- **Description:** Prints uptime, battery percentage, and free disk space
  on the Mac.
- **Notes:** No input needed — just the one "Run Script Over SSH" action
  from the template.

### Find Process

- **Actions:**
  1. **Ask for Input** — Input Type: Text, Prompt: "Search term"
  2. **Run Script Over SSH** (template settings)
- **Command:** `bash ~/remote.sh processes [Provided Input]` — type
  `bash ~/remote.sh processes ` then tap to insert the **Provided Input**
  variable from step 1 right after it; `[Provided Input]` is a variable
  chip in the field, not literal text.
- **Description:** Lists running processes whose name matches the search
  term, case-insensitive.
- **Notes:** Prompts for text input to fill in `<term>` each run.

### Kill Process

- **Actions:**
  1. **Ask for Input** — Input Type: Text, Prompt: "Process name to kill"
  2. **Show Alert** — Title: "Kill process?", Message: something like
     "This will force-quit any process matching [Provided Input].", make
     sure "Cancel" is enabled (tapping Cancel stops the Shortcut here,
     before anything runs)
  3. **Run Script Over SSH** (template settings)
- **Command:** `bash ~/remote.sh kill [Provided Input]` — type
  `bash ~/remote.sh kill ` then insert the **Provided Input** variable
  right after it.
- **Description:** Kills any process matching the given name.
- **Notes:** Destructive — the Show Alert confirmation step is required
  before the SSH action, since a kill can't be undone.

### Read File

- **Actions:**
  1. **Ask for Input** — Input Type: Text, Prompt: "File path to read"
  2. **Run Script Over SSH** (template settings)
- **Command:** `bash ~/remote.sh read-file [Provided Input]` — type
  `bash ~/remote.sh read-file ` then insert the **Provided Input** variable
  right after it.
- **Description:** Prints the contents of the given file.
- **Notes:** Prompts for text input to fill in `<path>` each run. Use an
  absolute path (e.g. `/Users/yourname/Desktop/notes.txt`).

### List Directory

- **Actions:**
  1. **Ask for Input** — Input Type: Text, Prompt: "Directory to list
     (leave blank for home folder)", no default value set
  2. **Run Script Over SSH** (template settings)
- **Command:** `bash ~/remote.sh list [Provided Input]` — type
  `bash ~/remote.sh list ` then insert the **Provided Input** variable
  right after it.
- **Description:** Lists the contents of the given directory in long
  form.
- **Notes:** Leaving the prompt blank sends an empty argument, which
  `remote.sh` treats as "no directory given" and defaults to the Mac's
  home folder.

### Run Saved Script

- **Actions:**
  1. **Ask for Input** — Input Type: Text, Prompt: "Script name (from
     mac/remote-scripts/)"
  2. **Run Script Over SSH** (template settings)
- **Command:** `bash ~/remote.sh run [Provided Input]` — type
  `bash ~/remote.sh run ` then insert the **Provided Input** variable
  right after it.
- **Description:** Runs a script that already exists in
  `mac/remote-scripts/` on the Mac.
- **Notes:** Prompts for text input to fill in `<script>` each run. Enter
  just the filename (e.g. `backup.sh`), not a path.

### Wake Screen

- **Command:** `bash ~/remote.sh wake-screen`
- **Description:** Briefly wakes the Mac's display.
- **Notes:** No input needed — just the one "Run Script Over SSH" action
  from the template.

---

## Home Screen setup

For any Shortcut above that you want one-tap access to:

1. Open the Shortcut in the Shortcuts app.
2. Tap the Share icon (square with an arrow pointing up).
3. Choose **Add to Home Screen**.
4. Optionally rename it and pick an icon/color, then tap **Add**.

To trigger one by voice instead:

1. Open the Shortcut, tap the settings (**⋯**) icon.
2. Tap **Add to Siri** and record a phrase, e.g. "Mac status" or "Wake my
   Mac's screen".

## Testing checklist

After building each Shortcut, run it once and confirm the output looks
right before relying on it:

- [ ] **Mac Status** — shows uptime, battery %, and disk free space
- [ ] **Find Process** — prompts for a term, shows matching processes (or
      "No processes matching …")
- [ ] **Kill Process** — shows the confirmation alert first; Cancel stops
      it; confirming kills the matching process
- [ ] **Read File** — prompts for a path, shows the file's contents (or a
      clear "not found/readable" error)
- [ ] **List Directory** — prompts for a path, shows a directory listing;
      leaving it blank lists the home folder
- [ ] **Run Saved Script** — prompts for a script name, runs it (or shows
      a "not found" error if it doesn't exist yet)
- [ ] **Wake Screen** — Mac's display wakes up, Shortcut shows the
      "Display wake triggered." confirmation
