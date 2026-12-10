#!/data/data/com.termux/files/usr/bin/bash
set -e
VER="REPLACE_VERSION"
REPO="GiJorge/memos-termux"
ASSET="memos-${VER}-termux-arm64.tar.gz"
SHA256="PASTE_NEW_HASH_HERE"

[ -d "$PREFIX/bin" ] || { echo "Run this inside Termux."; exit 1; }
[ "$(uname -m)" = "aarch64" ] || { echo "arm64 only. Detected: $(uname -m)"; exit 1; }
[ -d "$HOME/memos" ] && { echo "$HOME/memos exists. Move it first."; exit 1; }

pkg update -y && pkg install -y curl
mkdir -p "$HOME/memos/data"
curl -fL -o "$HOME/$ASSET" "https://github.com/$REPO/releases/download/v$VER/$ASSET"
echo "$SHA256  $HOME/$ASSET" | sha256sum -c - || { echo "Checksum mismatch."; exit 1; }
tar -xzf "$HOME/$ASSET" -C "$HOME/memos"
rm -f "$HOME/$ASSET"
chmod +x "$HOME/memos/memos"

cat > "$HOME/memos/start.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
export MEMOS_MODE=prod
export MEMOS_PORT=5230
export MEMOS_DATA=$HOME/memos/data
cd $HOME/memos
exec ./memos
EOF
chmod +x "$HOME/memos/start.sh"
echo "Done. Start with: ~/memos/start.sh  then open http://localhost:5230"
