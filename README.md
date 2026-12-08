# kucingoren

Repo ini berisi konfigurasi dan script untuk setup Termux server serta Docker.

## Isi repo

- `docker/` — berkaitan dengan setup Docker
- `docker/Dockerfile` — definisi image
- `docker/termux-server.sh` — script setup Termux server (sshd + web server sederhana)
- `copy_docker.sh` — script untuk menyalin folder docker ke server remote
- `backup_settings.sh` / `restore_settings.sh` / `restore_backup_settings.sh` — script cadangan dan pemulihan pengaturan
- `install_cli.sh` — instalasi CLI

## Prasyarat

- Jalankan script Termux-related di dalam Termux (Android).
- Untuk push ke GitHub, siapkan akses ke repo ini (token atau credential helper).

## Cara singkat

### Install Termux server

```bash
./docker/termux-server.sh install
```

Kalau ingin aktif otomatis saat Termux dibuka:

```bash
./docker/termux-server.sh install --boot
```

### Start / stop / status

```bash
./docker/termux-server.sh start
./docker/termux-server.sh stop
./docker/termux-server.sh status
```

### Info akses LAN

```bash
./docker/termux-server.sh lan-info
```

Baca `docker/termux-server.sh` untuk opsi lengkap (sshd, web, setup-password, dll).

### Copy folder docker ke server remote

```bash
./copy_docker.sh
```

Sesuaikan target di dalam `copy_docker.sh` jika perlu.

## Push ke GitHub

Script `git_push.sh` disediakan untuk memudahkan push.

```bash
chmod +x git_push.sh
GITHUB_TOKEN=<token> GITHUB_BRANCH=main ./git_push.sh
```

Jika tidak pakai token, script akan menggunakan autentikasi Git biasa (credential helper). `GITHUB_BRANCH` default ke `main`.

## Catatan

- Script-script di repo ini ditulis untuk keperluan personal dan bisa disesuaikan.
- Ubah konfigurasi seperti port, IP target, atau branch sesuai kebutuhan.
