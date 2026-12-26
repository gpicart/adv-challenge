"""Builds the Release's files for tools/release.sh, from an exported tree.

usage: release.py <tree> <out> <commit time> <plain|listing|dev>
  plain    the released mods
  listing  the same, with their mod index entries
  dev      the development-only mods alone
"""
import hashlib
import json
import os
import sys
import time
import zipfile

# The mod index's categories (gen1recomp-mod-index schema/mod.schema.json).
INDEX_CATEGORIES = {"GAMEPLAY", "CONTENT", "BALANCE", "ART", "AUDIO", "UI", "QOL", "TRANSLATION",
                    "TOTAL_CONVERSION", "LIBRARY", "TOOL", "OTHER"}
# From the repository's root into the mod's folder, unless it has its own.
SHARED = ("LICENSE.md", "README.md", "CHANGELOG.md")
# The mods that are never in a Release.  adv_battle until its last pull
# request (docs/dev/battle-plan.md).
DEV_ONLY = ("adv_battle",)
# What the listing takes from the manifest, so the two cannot disagree.
FROM_MANIFEST = ("version", "api", "game_version", "profile", "permissions", "games")


def read_json(*parts):
    with open(os.path.join(*parts), encoding="utf-8") as fh:
        return json.load(fh)


def read_bytes(path):
    with open(path, "rb") as fh:
        return fh.read()


def find_mods(tree, dev):
    """{id: manifest} of the released mods, or with `dev` of the DEV_ONLY ones."""
    mods = {}
    for name in sorted(os.listdir(tree)):
        if (name in DEV_ONLY) == dev and os.path.isfile(os.path.join(tree, name, "manifest.json")):
            mods[name] = read_json(tree, name, "manifest.json")
            if mods[name].get("id") != name:
                sys.exit(f"error: {name}/manifest.json names id {mods[name].get('id')}")
    if not mods and not dev:
        sys.exit("error: no folder with a manifest.json")
    return mods


def zip_entries(tree, mod_id):
    """Sorted (name in the zip, file or None for a folder), without tests/."""
    entries = [(f"{mod_id}/{name}", os.path.join(tree, name)) for name in SHARED
               if not os.path.exists(os.path.join(tree, mod_id, name))]
    for folder, dirs, files in os.walk(os.path.join(tree, mod_id)):
        rel = os.path.relpath(folder, tree).replace(os.sep, "/")
        if rel == mod_id and "tests" in dirs:
            dirs.remove("tests")
        entries.append((rel + "/", None))
        entries += [(f"{rel}/{name}", os.path.join(folder, name)) for name in files]
    return sorted(entries)


def write_zip(path, entries, when):
    """Fixed order, dates and permissions: one commit, one content."""
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for name, src in entries:
            info = zipfile.ZipInfo(name, when)
            info.create_system = 3
            if src is None:
                info.external_attr = (0o40755 << 16) | 0x10
                z.writestr(info, b"")
            else:
                info.external_attr = 0o100644 << 16
                info.compress_type = zipfile.ZIP_DEFLATED
                z.writestr(info, read_bytes(src))


def check_listing(where, meta, manifest):
    """The mod index refuses these; fail here, not on its pull request."""
    if meta.get("games") != manifest["games"]:
        sys.exit(f"error: {where}: games differ from the manifest's {manifest['games']}")
    if len(meta.get("summary", "")) > 200:
        sys.exit(f"error: {where}: summary over 200 characters")
    if len(meta.get("tags", [])) > 8:
        sys.exit(f"error: {where}: more than 8 tags")
    bad = set(meta.get("categories", [])) - INDEX_CATEGORIES
    if bad:
        sys.exit(f"error: {where}: categories {sorted(bad)} are not the index's")


def write_listing(tree, out, mod_id, manifest):
    template = os.path.join(tree, "docs", "dev", "index-listing", mod_id)
    meta = read_json(template, "meta.json")
    check_listing(f"docs/dev/index-listing/{mod_id}/meta.json", meta, manifest)
    meta.update({key: manifest[key] for key in FROM_MANIFEST})
    for key in ("dependencies", "conflicts"):
        if manifest.get(key):
            meta[key] = manifest[key]
    dest = os.path.join(out, "index-listing", "mods", f"{meta['author']}@{mod_id}")
    os.makedirs(dest, exist_ok=True)
    with open(os.path.join(dest, "meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    with open(os.path.join(dest, "description.md"), "wb") as fh:
        fh.write(read_bytes(os.path.join(template, "description.md")))
    print(f"  {dest}/")


def main():
    tree, out, stamp, mode = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
    when = time.gmtime(max(stamp, 315532800))[:6]  # zip dates start in 1980
    sums = []
    for mod_id, manifest in find_mods(tree, mode == "dev").items():
        name = f"{mod_id}-{manifest['version']}.zip"
        path = os.path.join(out, name)
        write_zip(path, zip_entries(tree, mod_id), when)
        sums.append(f"{hashlib.sha256(read_bytes(path)).hexdigest()}  {name}\n")
        print(f"  {path}")
        if mode == "listing":
            write_listing(tree, out, mod_id, manifest)
    with open(os.path.join(out, "sha256sums.txt"), "w", encoding="utf-8", newline="\n") as fh:
        fh.writelines(sums)
    print("".join(sums), end="")


main()
