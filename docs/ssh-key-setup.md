<!-- Step-by-step SSH key authentication setup instructions -->

# SSH Key Setup

This walks through generating an SSH key in the iOS Shortcuts app and
registering it on the Mac so Shortcuts can connect without a password
prompt every time.

## 1. Make sure Remote Login is on (Mac side)

1. On the Mac, open **System Settings** → **General** → **Sharing**.
2. Turn on **Remote Login**. (You can restrict it to your user account
   only, or leave it open to all users — either works for this project.)
3. Note the username shown there, or run `whoami` in Terminal — you'll
   need it for both the Shortcuts template and `setup-ssh.sh`.

`mac/setup-ssh.sh` also checks this for you and will print a reminder if
it's off, but it can't turn it on itself (that requires an admin
password prompt only you can approve).

## 2. Generate the SSH key in Shortcuts (iPhone side)

1. On the iPhone, open the **Shortcuts** app.
2. Create a new Shortcut (or open one you're building) and add the
   **Run Script Over SSH** action.
3. Tap the **Authentication** field and choose **SSH Key**.
4. If no key exists yet, Shortcuts offers to generate one — tap to
   generate it. (You can also do this ahead of time under the Settings
   app → **Shortcuts** → **Advanced** → **SSH Keys**.)
5. Once generated, tap the key to view it and **copy the public key**
   (the one marked "public" — never share the private key).

## 3. Register the public key on the Mac

1. On the Mac, open Terminal and run:

   ```
   bash mac/setup-ssh.sh
   ```

2. It first checks Remote Login status and prints a reminder if it's
   off (see step 1 above).
3. When prompted, paste the public key you copied from the iPhone in
   step 2, then press Enter.
4. The script will:
   - create `~/.ssh` if it doesn't exist
   - append the key to `~/.ssh/authorized_keys` (skipping it if that
     exact key is already there, so running the script twice is safe)
   - set `chmod 700 ~/.ssh` and `chmod 600 ~/.ssh/authorized_keys`
5. At the end it prints your Mac username and Tailscale IP — write both
   down for the Shortcuts template.

## 4. Finish setting up the Shortcut

1. Back in the Shortcuts app, fill in the rest of the **Run Script Over
   SSH** action:
   - **Host:** the Tailscale IP/hostname from `setup-ssh.sh`'s output
   - **Port:** `22`
   - **User:** your Mac username from `setup-ssh.sh`'s output
   - **Authentication:** SSH Key (already set from step 2)
2. Set the **Command** field to something simple to test, e.g.
   `bash ~/remote.sh status`.
3. Run the Shortcut. The first connection may ask you to trust the
   host's fingerprint — accept it. If it connects and shows output
   instead of a password prompt or connection error, the key is working.

If it fails, double-check: Remote Login is on, the Host/User values are
exact, and the public key pasted into `setup-ssh.sh` matches the one
shown in the Shortcuts app.

Once this works, move on to
[shortcuts-config.md](../ios-shortcuts/shortcuts-config.md) to build out
the rest of the Shortcuts.
