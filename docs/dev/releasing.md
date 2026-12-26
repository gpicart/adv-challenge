# Releasing

The launcher reads the version from the Release's tag, and looks for each mod's `<id>-<version>.zip` in it: `adv_challenge`, `adv_difficulty`, `adv_scaling`, `adv_exp` and `adv_battle` share one version and one Release.

1. A pull request sets the version in the five `manifest.json`, and in adv_challenge's dependencies, and turns the CHANGELOG's "Unreleased" heading into the version with the day's date.
2. Before it merges: `scripts/preflight.sh`, and every driver in the mods' `tests/drivers/` on the five games (CONTRIBUTING.md), with the mods taken from the built zips:

       tools/release.sh dist/
       for zip in dist/*.zip; do unzip -o "$zip" -d <folder>; done
       DRIVER_MODS=none tools/driver.sh <driver> <folder>/adv_challenge <folder>/adv_difficulty <folder>/adv_scaling <folder>/adv_exp <folder>/adv_battle

3. After the merge, from a fresh clone of `main`: `tools/release.sh --github dist/`. It writes the zips, `sha256sums.txt` and a `dist/index-listing/mods/gpicart@<id>/` each.
4. The Release is created as a **draft**: tag `v<version>` on the merge commit, not a pre-release, with the zips and `sha256sums.txt`. The owner publishes it. It also takes `advance-challenge-pictures.png`, the sheet of screenshots the README links: it is only in the Release, never in the repository.
5. Once it is public, a pull request to the mod index sends the folders of `index-listing/mods/`. Their fixed fields and descriptions live in `docs/dev/index-listing/<id>/`.
