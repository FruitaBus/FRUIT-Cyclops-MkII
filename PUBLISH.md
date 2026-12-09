# Initial GitHub publication

Proposed repository: `FruitaBus/FRUIT-Cyclops-MkII`. This kit does not create it remotely. It includes the exact historical v0.1.1 SDZ and matching source ZIP under `release-assets/`, excluded from Git so binaries remain release assets. Confirm the inherited command icon's redistribution rights before making the repository public. If not confirmed, create a private repository instead or hold publication pending review.

From this extracted directory (Git and GitHub CLI installed, authenticated to FruitaBus):

```sh
gh auth status
git init -b main
git add .
git commit -m "Initial Cyclops Mk II experimental source v0.1.1"
gh repo create FruitaBus/FRUIT-Cyclops-MkII --public --source=. --remote=origin --push --description "Experimental reinforced Cyclops unit mod for Zero-K by F.R.U.I.T. Industries"
```

If Git asks for identity, configure your preferred Git name/email locally. If workflow upload permissions are rejected, run `gh auth refresh -h github.com -s workflow` and retry `git push -u origin main`. If the repository was already created, do not create it again; inspect `git remote -v` and the remote history before pushing. Never force push.

Create a draft prerelease (single line works in CMD and macOS Terminal):

```sh
gh release create v0.1.1 release-assets/fruit_cyclops_mkii_v011.sdz release-assets/fruit_cyclops_mkii_v011.sdz.sha256 release-assets/fruit_cyclops_mkii_v011_mod-files.zip release-assets/fruit_cyclops_mkii_v011_mod-files.zip.sha256 release-assets/VALIDATION.txt release-assets/START_HERE.txt release-assets/PLAYTEST.md --repo FruitaBus/FRUIT-Cyclops-MkII --target main --title "Cyclops Mk II v0.1.1 - Cannon & Chassis Refinement" --notes-file release-assets/RELEASE_NOTES.md --draft --prerelease --latest=false
gh release view v0.1.1 --repo FruitaBus/FRUIT-Cyclops-MkII --web
```

After reviewing the seven assets, notes, licensing and experimental status:

```sh
gh release edit v0.1.1 --repo FruitaBus/FRUIT-Cyclops-MkII --draft=false --prerelease --latest=false
gh release view v0.1.1 --repo FruitaBus/FRUIT-Cyclops-MkII --json url,isDraft,isPrerelease,assets
```

No optional graphite binaries are published. Existing Redoubt and ZeroK-MacOS releases are untouched.
