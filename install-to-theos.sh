#!/usr/bin/env bash
set -euo pipefail

# Installs ActionSupport's header and NIC templates into Theos. Run it again to update them.
# Usage: ./install-to-theos.sh [path_to_theos]

THEOS="${1:-${THEOS:-$HOME/theos}}"

if [[ ! -x "$THEOS/bin/nicify.pl" ]]; then
    echo "error: nicify.pl not found at $THEOS/bin/nicify.pl" >&2
    echo "       Is THEOS set correctly?" >&2
    exit 1
fi

THEOS="$(cd "$THEOS" && pwd)"
cd "$(dirname "$0")"
REPO="$PWD"

echo "==> Installing the header to $THEOS/include/ActionSupport"
mkdir -p "$THEOS/include/ActionSupport" "$THEOS/templates"
cp Headers/ActionSupport/* "$THEOS/include/ActionSupport/"

# nicify.pl writes to the current folder, so keep that out of the repo.
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

for template in ActionSupportSwift ActionSupportObjC; do
    echo "==> Installing the $template template"
    "$THEOS/bin/nicify.pl" "$REPO/templates/$template"
    mv -f "iphone_$template.nic.tar" "$THEOS/templates/"
done

echo "==> Done. Make a project with: $THEOS/bin/nic.pl"
