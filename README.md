# memos-termux

Unofficial installer for [Memos](https://github.com/usememos/memos), the self-hosted note-taking app, on arm64 Android with Termux. Not affiliated with the Memos project.

The installer downloads the **official upstream release** and verifies its SHA-256 checksum before installing. Nothing is rebuilt or modified. No root and no Docker are needed.

**Status:** tested from a clean Termux install on a Samsung Galaxy M30, a Samsung Galaxy A07, and in a Termux Docker environment. Pinned to Memos **26.11.3**.

## Requirements

- Android phone, **arm64** (aarch64)
- Termux from **F-Droid or GitHub** (not the Play Store version)
- About 100 MB free space

## Install

```bash
pkg install -y git
git clone https://github.com/GiJorge/memos-termux
bash memos-termux/install.sh
~/memos/start.sh
```

Open `http://localhost:5230` and create your account. From other devices on your Wi-Fi use `http://<phone-ip>:5230` (find the IP in Wi-Fi settings or with `ifconfig wlan0`).

Files live in `~/memos`, and all your data (database and uploads) is in `~/memos/data`.

## Keep it running

Android may kill background processes. To reduce that:

- Set Termux battery usage to **Unrestricted**.
- Run the server inside `tmux` (`pkg install tmux`, then `tmux new -s memos` and `~/memos/start.sh`; detach with Ctrl+B, then D).
- Use [Termux:Boot](https://github.com/termux/termux-boot) to start it on boot.
- On Android 12+, the phantom process killer can end Termux services. With root or adb you can disable it:
  ```bash
  device_config put activity_manager max_phantom_processes 2147483647
  settings put global settings_enable_monitor_phantom_procs false
  ```

## Backup

Stop the server, then copy the data folder:

```bash
cp -a ~/memos/data ~/memos-data-backup
```

## Update or reinstall

The installer refuses to run if `~/memos` already exists, so your data is never overwritten. To update:

```bash
# stop the server first (Ctrl+C or close its tmux session)
mv ~/memos/data ~/memos-data-backup
rm -rf ~/memos
cd ~/memos-termux && git pull
bash ~/memos-termux/install.sh
rm -rf ~/memos/data
mv ~/memos-data-backup ~/memos/data
```

The installer is pinned to one Memos version. A new Memos release needs a new version and checksum in `install.sh` first.

## How it works

`install.sh` downloads `memos_26.11.3_linux_arm64.tar.gz` from the official Memos releases page, checks its SHA-256, and copies the binary to `~/memos`. It also writes `~/memos/start.sh`, which sets the data folder, port (5230) and the certificate path (`SSL_CERT_FILE`), and takes a wake lock.

## Known limitations

- arm64 only.
- The upstream binary is a static Linux build, not an Android build. Notes, login and uploads work, but outbound network features (webhooks, link previews, SSO, S3 storage) may fail because Termux has no `/etc/resolv.conf` and no system CA store. These are untested here, so please report results.
- The installer is pinned to one Memos version; check the Memos releases page for newer ones.

## Support

This is an unofficial installer. Please report installer problems in this repository's issues, not to the Memos project. Memos itself is developed at https://github.com/usememos/memos.

## License

The scripts in this repository are released under the [MIT License](LICENSE). Memos is also MIT licensed by its authors; its binary is downloaded from the official release at install time and is not redistributed here.
