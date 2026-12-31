#!/bin/sh
# Install yt-sub-curl.
#
# Usage:
#   ./install.sh [--prefix DIR] [--bindir DIR]
#
# Environment:
#   PREFIX   install prefix (default: $HOME/.local)
#   BINDIR   destination directory (default: $PREFIX/bin)
#
# yt-sub-curl is a single self-contained Python executable. Its speech-to-text
# environment (faster-whisper in a uv venv under ~/.local/share/yt-sub-curl)
# is created automatically on first use, so this installer only copies the
# program and checks the external dependencies.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SRC="$SCRIPT_DIR/yt-sub-curl"
PREFIX="${PREFIX:-}"
BINDIR="${BINDIR:-}"

usage() {
    cat <<EOF
Usage: $0 [options]

Install the yt-sub-curl executable.

Options:
  --prefix DIR   install prefix; binary goes to DIR/bin (default: ~/.local)
  --bindir DIR   install into DIR directly (overrides --prefix/bin)
  -h, --help     show this help

Environment:
  PREFIX, BINDIR  same as --prefix and --bindir

Requirements checked after installation:
  python3 >= 3.10, yt-dlp, ffmpeg (for speech-to-text),
  uv (only once, if the Whisper venv does not exist yet)
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        --prefix)
            [ $# -ge 2 ] || { echo "error: --prefix requires an argument" >&2; exit 2; }
            PREFIX="$2"
            shift 2
            ;;
        --prefix=*)
            PREFIX=${1#*=}
            shift
            ;;
        --bindir)
            [ $# -ge 2 ] || { echo "error: --bindir requires an argument" >&2; exit 2; }
            BINDIR="$2"
            shift 2
            ;;
        --bindir=*)
            BINDIR=${1#*=}
            shift
            ;;
        *)
            echo "error: unknown argument: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

[ -n "$PREFIX" ] || PREFIX="$HOME/.local"
[ -n "$BINDIR" ] || BINDIR="$PREFIX/bin"

if [ ! -f "$SRC" ]; then
    echo "error: yt-sub-curl source not found next to installer: $SRC" >&2
    exit 1
fi

PY=$(command -v python3 2>/dev/null || true)
if [ -z "$PY" ]; then
    echo "error: python3 is required (3.10 or newer)" >&2
    exit 1
fi
if ! "$PY" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)'; then
    ver=$("$PY" -c 'import platform; print(platform.python_version())' 2>/dev/null || echo unknown)
    echo "error: python3 >= 3.10 is required (found $ver)" >&2
    exit 1
fi

mkdir -p "$BINDIR"
DEST="$BINDIR/yt-sub-curl"
TMP="$DEST.tmp.$$"
trap 'rm -f "$TMP"' EXIT HUP INT TERM

cp "$SRC" "$TMP"
chmod 0755 "$TMP"
mv -f "$TMP" "$DEST"
trap - EXIT HUP INT TERM

if ! "$DEST" --version >/dev/null 2>&1; then
    echo "error: installed file failed to run: $DEST" >&2
    exit 1
fi
VERSION=$("$DEST" --version 2>/dev/null || echo "yt-sub-curl")

echo "Installed $VERSION to $DEST"

status=0

if ! command -v yt-dlp >/dev/null 2>&1; then
    echo "warning: yt-dlp not found in PATH (required to access YouTube)" >&2
    echo "         Arch: sudo pacman -S yt-dlp   or   pipx install yt-dlp" >&2
    status=1
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "warning: ffmpeg not found in PATH (required for speech-to-text fallback)" >&2
    echo "         Arch: sudo pacman -S ffmpeg" >&2
    status=1
fi

if [ ! -x "$HOME/.local/share/yt-sub-curl/venv/bin/python" ] && ! command -v uv >/dev/null 2>&1; then
    echo "warning: uv not found in PATH (needed once to install faster-whisper" >&2
    echo "         on the first speech-to-text run)" >&2
    echo "         Install: curl -LsSf https://astral.sh/uv/install.sh | sh" >&2
    echo "         or Arch: sudo pacman -S uv" >&2
    status=1
fi

case ":${PATH:-}:" in
    *":$BINDIR:"*)
        ;;
    *)
        echo
        echo "Note: $BINDIR is not in your PATH. Add it, for example:"
        echo "  sh/bash:  export PATH=\"$BINDIR:\$PATH\""
        echo "  nu:       \$env.PATH = (\$env.PATH | prepend '$BINDIR')"
        ;;
esac

cat <<EOF

Quick start:
  yt-sub-curl "URL" > transcript.txt    # transcript on stdout, progress on stderr
  yt-sub-curl -o transcript.txt "URL"   # save atomically to a file
  yt-sub-curl -O "URL"                  # save as "<video title>.txt"
  yt-sub-curl -l zh "URL"               # choose subtitle language / STT hint
  yt-sub-curl --help

The Whisper model and venv (~/.local/share/yt-sub-curl) are set up on first
speech-to-text use; the default model is large-v3-turbo (1.6 GB download).
EOF

exit "$status"
