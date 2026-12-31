#!/usr/bin/env bash
# Build and install yt-sub-curl with plain bash (no special packaging tool required).
#
# Usage:
#   ./build.sh [--prefix DIR] [--no-build] [--help]
#
# Environment:
#   PREFIX      install prefix (default: $HOME/.local)
#   DESTDIR     staging directory prepended to PREFIX
#   BUILD_DEPS  set to 1 to also fetch JS/Flutter dependencies (needs network)
#   BUILD_FRONTEND  set to 1 to build the web frontend (needs pnpm/npm + network)

set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PKGNAME="yt-sub-curl"
PREFIX="${PREFIX:-$HOME/.local}"
DESTDIR="${DESTDIR:-}"
NO_BUILD=0
INSTALL_ROOT="${DESTDIR}${PREFIX}"

usage() {
    cat <<EOF
Usage: $0 [options]

Build and install $PKGNAME into PREFIX (default: ~/.local).

Options:
  --prefix DIR   install prefix (default: ~/.local)
  --no-build     skip build step, install only
  -h, --help     show this help

Environment: PREFIX, DESTDIR, BUILD_DEPS, BUILD_FRONTEND
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --prefix) [ $# -ge 2 ] || { echo "error: --prefix needs a value" >&2; exit 2; }; PREFIX="$2"; shift 2 ;;
        --prefix=*) PREFIX="${1#*=}"; shift ;;
        --no-build) NO_BUILD=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done
INSTALL_ROOT="${DESTDIR}${PREFIX}"

do_build() {
    python3 -c "import ast; ast.parse(open('yt-sub-curl').read())" 
}

do_install() {
    install -Dm644 LICENSE "$INSTALL_ROOT/share/licenses/$PKGNAME/LICENSE"
    install -Dm755 yt-sub-curl "$INSTALL_ROOT/bin/yt-sub-curl"
    install -d "$INSTALL_ROOT/share/$PKGNAME"
    install -Dm644 README.md "$INSTALL_ROOT/share/$PKGNAME/README.md"
    install -Dm644 install.sh "$INSTALL_ROOT/share/$PKGNAME/install.sh"
}

if [ "$NO_BUILD" -eq 0 ]; then
    do_build
fi
do_install
find "$INSTALL_ROOT" -type d -name '__pycache__' -prune -exec rm -rf {} + 2>/dev/null || true
echo "Installed $PKGNAME to $INSTALL_ROOT"
