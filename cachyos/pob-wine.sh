#!/usr/bin/env bash
# TEMPORARY: the Windows Path of Building (PoE1) under Wine, installed next to rusty-path-of-building.
#
# Why: PoB 2.68 uses compound assignment (`+=`, `..=`), which stock LuaJIT can't parse, so Rusty PoB
# refuses the update. https://github.com/meehl/rusty-path-of-building/issues/67
# Once a Rusty release fixes that, run `./pob-wine.sh uninstall` and delete this file.
#
#   ./pob-wine.sh install     download the portable build, create the Wine prefix, launcher + .desktop
#   ./pob-wine.sh uninstall   remove all of it (shared builds folder is left untouched)
#
# Builds are shared with Rusty PoB: <app>/Builds links to Rusty's Builds folder.
# PoB updates itself in-app after this, the same way it does on Windows.
set -euo pipefail

ROOT="$HOME/.local/opt/pob-wine"
APP="$ROOT/app"
PREFIX="$ROOT/prefix"
BIN="$HOME/.local/bin/pob-wine"
DESKTOP="$HOME/.local/share/applications/pob-wine.desktop"
RUSTY_BUILDS="$HOME/.local/share/RustyPathOfBuilding1/userdata/Path of Building/Builds"
REPO="PathOfBuildingCommunity/PathOfBuilding"
ASSET="PathOfBuildingCommunity-Portable.zip"

install() {
    command -v wine >/dev/null || { echo "wine is not installed (cachyos-gaming-meta)" >&2; exit 1; }

    if [[ ! -f "$APP/Path of Building.exe" ]]; then
        tmp="$(mktemp -d)"; trap 'rm -rf "${tmp:-}"' EXIT
        # Latest release + its sha256 from the GitHub API.
        local meta url sha
        meta="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")"
        read -r url sha < <(python3 -I -c '
import json, sys
r = json.load(sys.stdin)
a = next(a for a in r["assets"] if a["name"] == sys.argv[1])
print(a["browser_download_url"], a["digest"].removeprefix("sha256:"))' "$ASSET" <<<"$meta")
        echo "==> Downloading $url"
        curl -fL --progress-bar -o "$tmp/pob.zip" "$url"
        echo "$sha  $tmp/pob.zip" | sha256sum -c --quiet
        mkdir -p "$APP"
        bsdtar -xf "$tmp/pob.zip" -C "$APP"
    fi

    # Share builds with Rusty PoB.
    if [[ -d "$RUSTY_BUILDS" && ! -L "$APP/Builds" ]]; then
        if [[ -d "$APP/Builds" ]]; then rmdir "$APP/Builds" 2>/dev/null || { echo "$APP/Builds is not empty; leaving it" >&2; }; fi
        [[ -e "$APP/Builds" ]] || ln -s "$RUSTY_BUILDS" "$APP/Builds"
    fi

    if [[ ! -d "$PREFIX" ]]; then
        echo "==> Creating Wine prefix $PREFIX"
        WINEPREFIX="$PREFIX" WINEDEBUG=-all wineboot -i >/dev/null 2>&1
    fi

    mkdir -p "$(dirname "$BIN")" "$(dirname "$DESKTOP")"
    cat > "$BIN" <<EOF
#!/usr/bin/env bash
# TEMPORARY, see ~/dotfiles/cachyos/pob-wine.sh
cd "$APP"
WINEPREFIX="$PREFIX" WINEDEBUG=-all exec wine "Path of Building.exe" "\$@"
EOF
    chmod +x "$BIN"

    cat > "$DESKTOP" <<EOF
[Desktop Entry]
Name=Path of Building 1 (Wine)
Comment=Windows PoB under Wine (temporary, until Rusty PoB supports 2.68)
Exec=$BIN
Terminal=false
Type=Application
Categories=Game;
Keywords=poe;pob;poe1;pob1;path;exile;wine;
Icon=rusty-path-of-building
StartupWMClass=path of building.exe
EOF
    echo "==> Installed: run 'pob-wine' or 'Path of Building 1 (Wine)' from the launcher"
}

uninstall() {
    [[ -L "$APP/Builds" ]] && rm "$APP/Builds"   # unlink first so rm -rf can't follow it
    rm -rf "$ROOT" "$BIN" "$DESKTOP"
    echo "==> Removed pob-wine (builds in Rusty PoB's folder are untouched)"
}

case "${1:-}" in
    install)   install ;;
    uninstall) uninstall ;;
    *)         echo "usage: $0 install|uninstall" >&2; exit 1 ;;
esac
