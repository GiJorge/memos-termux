#!/data/data/com.termux/files/usr/bin/bash
# Unofficial Memos installer for Termux (arm64)
set -e
VER="26.11.3"
REPO="GiJorge/memos-termux"
ASSET="memos-${VER}-termux-arm64.tar.gz"
SHA256="22fb09d91e8161911d146fe4256baf82ac54b1a58b7b56449828234cad8a02c2"
DIR="$HOME/memos"

[ -d "$PREFIX/bin" ] || { echo "Run this inside Termux."; exit 1; }
[ "$(uname -m)" = "aarch64" ] || { echo "arm64 only. Detected: $(uname -m)"; exit 1; }
[ -d "$DIR" ] && { echo "$DIR already exists. Move it first, then rerun."; exit 1; }

pkg update -y && pkg install -y curl
mkdir -p "$DIR/data"
curl -fL -o "$HOME/$ASSET" "https://github.com/$REPO/releases/download/$VER/$ASSET"
echo "$SHA256  $HOME/$ASSET" | sha256sum -c - || { echo "Checksum mismatch, aborting."; exit 1; }
tar -xzf "$HOME/$ASSET" -C "$DIR"
rm -f "$HOME/$ASSET"
chmod +x "$DIR/memos"

cat > "$DIR/start.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
export MEMOS_MODE=prod
export MEMOS_PORT=5230
export MEMOS_DATA=$HOME/memos/data
cd $HOME/memos
exec ./memos
EOF
chmod +x "$DIR/start.sh"
echo "Done. Start with: ~/memos/start.sh   then open http://localhost:5230"
