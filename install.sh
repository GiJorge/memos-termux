#!/data/data/com.termux/files/usr/bin/bash
# Unofficial Memos installer for Termux (arm64) — single-file version
set -e

VER="26.11.3"
REPO="GiJorge/memos-termux"
ASSET="memos-${VER}-termux-arm64.tar.gz"
SHA256="PASTE_HASH"
DIR="$HOME/memos"
ARCHIVE="$HOME/$ASSET"

[ -d "$PREFIX/bin" ] || { echo "Run this inside Termux."; exit 1; }
[ "$(uname -m)" = "aarch64" ] || { echo "arm64 only. Detected: $(uname -m)"; exit 1; }
[ -d "$DIR" ] && { echo "$DIR already exists. Move it first, then rerun."; exit 1; }

pkg update -y && pkg install -y curl
mkdir -p "$DIR/data"

curl -fL -o "$ARCHIVE" "https://github.com/$REPO/releases/download/$VER/$ASSET"

if [ -n "$SHA256" ] && [ "$SHA256" != "PASTE_HASH" ]; then
  echo "$SHA256  $ARCHIVE" | sha256sum -c - || {
    echo "Checksum mismatch, aborting."
    rm -f "$ARCHIVE"
    exit 1
  }
else
  echo "Skipping SHA-256 check (no real hash set)."
fi

tar -xzf "$ARCHIVE" -C "$DIR"
rm -f "$ARCHIVE"
chmod +x "$DIR/memos"

cat > "$DIR/start.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
export MEMOS_MODE=prod
export MEMOS_PORT=5230
export MEMOS_DATA="$HOME/memos/data"
cd "$HOME/memos"
exec ./memos
EOF

chmod +x "$DIR/start.sh"
echo "Done. Start with: ~/memos/start.sh   then open http://localhost:5230"
