# GitHub Daily Backup

[Français](README.md) · **English**

Every day, a full copy of **all your GitHub repositories**, private ones included, on your computer or your Google Drive. If a repository gets deleted or overwritten, or your account has a problem, you still have your copy.

- No setup: it finds your account by itself.
- Never touches GitHub: it only reads.
- Keeps one copy per day for 30 days, then removes the oldest.
- Branches deleted on GitHub stay in the copy.

## Install

### Windows

1. Download this repository: green **Code → Download ZIP** button, then unzip it.
2. Double-click **`install-windows.cmd`**. If Windows says "Windows protected your PC", click **More info → Run anyway**.
3. The window shows an 8-character code and asks you to press Enter: a GitHub page opens, paste the code, sign in and accept. If asked "Authenticate Git with your GitHub credentials?", answer **Y**.

That's it. The installer adds Git and GitHub CLI if they're missing, schedules the backup every day at noon (or at the next start-up if the PC was off), then runs a first backup.

### Mac and Linux

1. Download and unzip this repository.
2. Open a Terminal in that folder (on Mac: right-click the folder → **Services → New Terminal at Folder**), then type: `bash mac-linux/install.sh`
3. The Terminal shows an 8-character code: a GitHub page opens, paste the code, sign in and accept. If asked "Authenticate Git with your GitHub credentials?", answer **Y**.

On Mac, [Homebrew](https://brew.sh) is needed to install Git and GitHub CLI automatically. The backup runs at noon if the computer is on. To write to Google Drive on Mac, you may need to allow `cron` in **System Settings → Privacy & Security → Full Disk Access**; if something goes wrong, look at `~/GitHub-Backup/cron.log`.

## Where are my copies?

- If **Google Drive for desktop** is installed: in the **GitHub Backup** folder of your Drive.
- Otherwise: in **Documents\GitHub Backup** (Windows) or **~/GitHub Backup** (Mac, Linux).

One sub-folder per day (`2026-01-15`), with one `.bundle` file per repository. The **log.txt** file says what happened each day.

The tool also keeps a working copy in **GitHub-Backup** (with a dash) in your home folder: it's what makes backups fast, don't delete it.

Space: 30 days of full copies can fill Google Drive's free 15 GB if your repositories are big. Lower `-KeepDays` then (see Settings).

## Restore a repository

A `.bundle` file is a complete Git repository in a single file. To turn it back into a normal folder:

```
git clone "path/to/account__repo.bundle" my-repo
```

## Settings (optional)

| Windows option | Mac/Linux option | What it does | Default |
|---|---|---|---|
| `-Destination` | `--dest` | Folder for the copies | Google Drive or Documents |
| `-KeepDays` | `--keep-days` | Days of copies kept | 30 |
| `-Owner` | `--owner` | Account or organization to back up (repeatable) | your account |

These options are for running the backup by hand. Example to also back up an organization, in Windows **Command Prompt**:
`powershell -ExecutionPolicy Bypass -File "%USERPROFILE%\GitHub-Backup\backup.ps1" -Owner myaccount,my-organization`

## Uninstall

- Windows: double-click **`uninstall-windows.cmd`**.
- Mac and Linux: `bash mac-linux/install.sh --uninstall`

Copies already made are not deleted.

## Good to know

- The installer sets Git to use your GitHub CLI sign-in (`gh auth setup-git`), which is what lets it copy private repositories.
- On Mac and Linux, a copy of your GitHub sign-in is kept in `~/GitHub-Backup/.gh-token`, readable only by you, because the daily task can't open the system keyring. Uninstalling removes it.

## License

[MIT](LICENSE): free to use, change and share.
