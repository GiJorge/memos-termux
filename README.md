# memos-termux

Unofficial installer for [Memos](https://github.com/usememos/memos) on arm64 Android with Termux. Not affiliated with the Memos project.

The binary is an unmodified build of Memos 26.11.3, compiled natively in Termux. Source: https://github.com/usememos/memos/tree/26.11.3

## Install

```bash
pkg install -y git
git clone https://github.com/GiJorge/memos-termux
bash memos-termux/install.sh
~/memos/start.sh
```

Open `http://localhost:5230` and create your account. From other devices on your Wi-Fi use `http://<phone-ip>:5230`.

## Keep it running

- Set Termux battery usage to Unrestricted.
- On Android 12+ the system may kill background processes; with root or adb, disable the phantom process killer.
- Run in `tmux`, or use Termux:Boot to start on boot.

## Backup

Everything lives in `~/memos/data` (database and uploads). Stop the server and copy that folder.

## Limitations

arm64 only. Reinstalling keeps `~/memos/data`, but the installer refuses to run if `~/memos` exists, so move it aside first.

## How it works

The installer downloads the official upstream release (`memos_26.11.3_linux_arm64.tar.gz`) from the Memos GitHub releases page and verifies its SHA-256 before installing. Nothing is rebuilt or modified.

Known limitation: the upstream binary is a static Linux build, not an Android build. Outbound network features (webhooks, link previews, SSO, S3) may fail because Termux has no `/etc/resolv.conf` and no system CA store. The start script sets `SSL_CERT_FILE` for certificates.

## License

The scripts in this repository are released under the [MIT License](LICENSE).
The prebuilt binary is an unmodified build of [Memos](https://github.com/usememos/memos),
which is also MIT licensed; its license is included as [LICENSE-memos](LICENSE-memos).
