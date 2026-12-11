#!/data/data/com.termux/files/usr/bin/bash
# Unofficial Memos installer for Termux (arm64). Downloads the official upstream release.
set -e
VER="26.11.3"
ASSET="memos_${VER}_linux_arm64.tar.gz"
URL="https://github.com/usememos/memos/releases/download/$VER/$ASSET"
SHA256="96a31f7a22a30b2a1164b3242467fdc1c2f21b0342599b5337b91729a04793e1"
DIR="$HOME/memos"

echo "$SHA256" | grep -Eq '^[0-9a-f]{64}$' || { echo "Installer has no valid checksum set."; exit 1; }
[ -d "$PREFIX/bin" ] || { echo "Run this inside Termux."; exit 1; }
[ "$(uname -m)" = "aarch64" ] || { echo "arm64 only. Detected: $(uname -m)"; exit 1; }
[ -d "$DIR" ] && { echo "$DIR already exists. Move it first, then rerun."; exit 1; }

pkg update -y && pkg install -y curl ca-certificates
TMP="$(mktemp -d)"
curl -fL -o "$TMP/$ASSET" "$URL"
echo "$SHA256  $TMP/$ASSET" | sha256sum -c - || { echo "Checksum mismatch, aborting."; rm -rf "$TMP"; exit 1; }
tar -xzf "$TMP/$ASSET" -C "$TMP"
BIN="$(find "$TMP" -type f -name memos | head -1)"
[ -n "$BIN" ] || { echo "memos binary not found in archive."; rm -rf "$TMP"; exit 1; }

mkdir -p "$DIR/data"
cp "$BIN" "$DIR/memos"
chmod +x "$DIR/memos"
rm -rf "$TMP"

cat > "$DIR/start.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
export MEMOS_MODE=prod
export MEMOS_PORT=5230
export MEMOS_DATA=$HOME/memos/data
export SSL_CERT_FILE=$PREFIX/etc/tls/cert.pem
cd $HOME/memos
exec ./memos
EOF
chmod +x "$DIR/start.sh"
echo "Done. Start with: ~/memos/start.sh   then open http://localhost:5230"
