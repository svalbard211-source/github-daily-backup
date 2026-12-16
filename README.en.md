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
2. Double-click **`install-windows.cmd`**.
3. If a GitHub page opens, sign in and accept.

That's it. The installer adds Git and GitHub CLI if they're missing, schedules the backup every day at noon (or at the next start-up if the PC was off), then runs a first backup.

### Mac and Linux

1. Download and unzip this repository.
2. Open a Terminal in the folder and type: `./mac-linux/install.sh`
3. If a GitHub page opens, sign in and accept.

On Mac, [Homebrew](https://brew.sh) is needed to install Git and GitHub CLI automatically. The backup runs at noon if the computer is on.

## Where are my copies?

- If **Google Drive for desktop** is installed: in the **GitHub Backup** folder of your Drive.
- Otherwise: in **Documents\GitHub Backup** (Windows) or **~/GitHub Backup** (Mac, Linux).

One sub-folder per day (`2026-01-15`), with one `.bundle` file per repository. The **log.txt** file says what happened each day.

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

These options are for running the backup by hand. Example to also back up an organization, on Windows:
`powershell -ExecutionPolicy Bypass -File "%USERPROFILE%\GitHub-Backup\backup.ps1" -Owner myaccount,my-organization`

## Uninstall

- Windows: double-click **`uninstall-windows.cmd`**.
- Mac and Linux: `./mac-linux/install.sh --uninstall`

Copies already made are not deleted.

## License

[MIT](LICENSE): free to use, change and share.
