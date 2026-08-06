# remote-scripts

Drop any `.sh` script in this folder, then trigger it from an iPhone
Shortcut's "Run Script Over SSH" action with:

    bash ~/remote.sh run <script-name>

Scripts are matched by filename only — any path component you pass is
stripped, so subfolders in here are never searched. Keep every script
directly inside `remote-scripts/`.

<!-- example: backup.sh — could rsync a folder to an external drive or NAS. Not implemented; add your own. -->
