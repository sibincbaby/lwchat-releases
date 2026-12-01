#!/bin/sh
# lwchat installer for macOS (Apple Silicon) and Linux (x86_64). One command, no choices:
#   curl -fsSL https://raw.githubusercontent.com/sibincbaby/lwchat-releases/main/install.sh | sh
# Optional: LWCHAT_VERSION=v0.5.0 to pin a release (default: latest).
set -eu

REPO="sibincbaby/lwchat-releases"

say() { printf '%s\n' "$*"; }
die() { printf 'lwchat install: %s\n' "$*" >&2; exit 1; }

command -v curl >/dev/null 2>&1 || die "curl is required"
command -v tar >/dev/null 2>&1 || die "tar is required"

case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) plat=macos-arm64 ;;
    Linux-x86_64 | Linux-amd64) plat=linux-x86_64 ;;
    Darwin-x86_64) die "Intel Macs are not supported yet (Apple Silicon and Linux x86_64 only)" ;;
    *) die "unsupported platform: $(uname -s) $(uname -m)" ;;
esac

if [ -n "${LWCHAT_VERSION:-}" ]; then
    base="https://github.com/$REPO/releases/download/$LWCHAT_VERSION"
else
    base="https://github.com/$REPO/releases/latest/download"
fi
file="lwchat-$plat.tar.gz"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

say "Downloading $file ..."
curl -fsSL "$base/$file" -o "$tmp/$file" || die "download failed: $base/$file"
curl -fsSL "$base/SHA256SUMS" -o "$tmp/SHA256SUMS" || die "could not download SHA256SUMS"

want=$(grep " $file\$" "$tmp/SHA256SUMS" | cut -d' ' -f1)
[ -n "$want" ] || die "no checksum listed for $file"
if command -v sha256sum >/dev/null 2>&1; then
    got=$(sha256sum "$tmp/$file" | cut -d' ' -f1)
else
    got=$(shasum -a 256 "$tmp/$file" | cut -d' ' -f1)
fi
[ "$got" = "$want" ] || die "checksum mismatch for $file (expected $want, got $got)"

tar xzf "$tmp/$file" -C "$tmp"
"$tmp/lwchat" install

case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) say ""
       say "Add ~/.local/bin to your PATH, then open a new terminal:"
       say "  echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.zshrc   # or ~/.bashrc" ;;
esac
