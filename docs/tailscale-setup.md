<!-- Step-by-step Tailscale install/config instructions -->

# Tailscale Setup

Tailscale creates a private network between your Mac and iPhone so the
iPhone can reach the Mac by hostname/IP from anywhere, without opening any
ports on your router. Do this once before anything else in this project.

## 1. Install Tailscale on the Mac

1. Go to <https://tailscale.com/download/mac> and download the macOS app
   (or install via the Mac App Store, or `brew install --cask tailscale`
   if you use Homebrew).
2. Open the Tailscale app from Applications.
3. Click **Sign in** and log in with whichever account you'll use for
   both devices (Google, Microsoft, GitHub, Apple, or email).
4. Once signed in, the menu bar icon shows a checkmark — the Mac is now
   on your Tailscale network ("tailnet").

## 2. Install Tailscale on the iPhone

1. Open the App Store and install **Tailscale**.
2. Open the app and sign in with the **same account** you used on the
   Mac.
3. Tap **Connect** / enable the VPN toggle when prompted. iOS will ask
   you to approve adding a VPN configuration — allow it.

## 3. Find the Mac's Tailscale hostname/IP

You'll need this value for `ios-shortcuts/shortcuts-config.md` later
(the Host field in every Shortcut).

- **On the Mac:** open Terminal and run:

  ```
  tailscale ip -4
  ```

  This prints the Mac's Tailscale IPv4 address (e.g. `100.x.x.x`).

- **Or use the MagicDNS hostname** (usually easier to remember): open the
  Tailscale menu bar app on the Mac, or the Tailscale admin console at
  <https://login.tailscale.com/admin/machines>, and note the machine
  name shown there (e.g. `my-mac.tailnet-name.ts.net`).

Either the IP or the MagicDNS hostname works as the Host field in the
iOS Shortcuts. Write it down — you'll paste it into every Shortcut.

## 4. Confirm the two devices can see each other

On the iPhone, open the Tailscale app and check that the Mac appears in
the device list with an "active" or "connected" status. If it shows
offline, make sure the Mac isn't asleep and that Tailscale is running on
it (menu bar icon present).

Once both devices show connected, move on to
[ssh-key-setup.md](ssh-key-setup.md).
