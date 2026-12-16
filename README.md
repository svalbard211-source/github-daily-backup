# Sauvegarde quotidienne GitHub

**Français** · [English](README.en.md)

Chaque jour, une copie complète de **tous tes dépôts GitHub**, privés compris, sur ton ordinateur ou ton Google Drive. Si un dépôt est supprimé, écrasé ou si ton compte a un problème, tu as toujours ta copie.

- Aucun réglage : il trouve ton compte tout seul.
- Ne touche jamais à GitHub : il ne fait que lire.
- Garde une copie par jour pendant 30 jours, puis efface les plus anciennes.
- Les branches supprimées sur GitHub restent dans la copie.

## Installation

### Windows

1. Télécharge ce dépôt : bouton vert **Code → Download ZIP**, puis décompresse-le.
2. Double-clique sur **`install-windows.cmd`**.
3. Si une page GitHub s'ouvre, connecte-toi et accepte.

C'est tout. L'installeur ajoute Git et GitHub CLI s'ils manquent, programme la sauvegarde tous les jours à midi (ou au prochain démarrage si le PC était éteint), puis lance une première sauvegarde.

### Mac et Linux

1. Télécharge et décompresse ce dépôt.
2. Ouvre un Terminal dans le dossier et tape : `./mac-linux/install.sh`
3. Si une page GitHub s'ouvre, connecte-toi et accepte.

Sur Mac, il faut [Homebrew](https://brew.sh) pour installer Git et GitHub CLI automatiquement. La sauvegarde tourne à midi si l'ordinateur est allumé.

## Où sont mes copies ?

- Si **Google Drive pour ordinateur** est installé : dans le dossier **GitHub Backup** de ton Drive.
- Sinon : dans **Documents\GitHub Backup** (Windows) ou **~/GitHub Backup** (Mac, Linux).

Un sous-dossier par jour (`2026-01-15`), avec un fichier `.bundle` par dépôt. Le fichier **log.txt** dit ce qui s'est passé chaque jour.

## Récupérer un dépôt

Un fichier `.bundle` est un dépôt Git complet dans un seul fichier. Pour le remettre en dossier normal :

```
git clone "chemin/vers/compte__depot.bundle" mon-depot
```

## Réglages (facultatif)

| Option Windows | Option Mac/Linux | Rôle | Par défaut |
|---|---|---|---|
| `-Destination` | `--dest` | Dossier des copies | Google Drive ou Documents |
| `-KeepDays` | `--keep-days` | Jours de copies gardés | 30 |
| `-Owner` | `--owner` | Compte ou organisation à sauvegarder (répétable) | ton compte |

Ces options servent quand tu lances la sauvegarde à la main. Exemple pour sauvegarder aussi une organisation, sur Windows :
`powershell -ExecutionPolicy Bypass -File "%USERPROFILE%\GitHub-Backup\backup.ps1" -Owner moncompte,mon-organisation`

## Désinstaller

- Windows : double-clique sur **`uninstall-windows.cmd`**.
- Mac et Linux : `./mac-linux/install.sh --uninstall`

Tes copies déjà faites ne sont pas effacées.

## Licence

[MIT](LICENSE) : libre d'utilisation, de modification et de partage.
