#!/data/data/com.termux/files/usr/bin/bash
# Termux Server Setup Script
# Setup SSH server + Web server sederhana di Termux
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; }

usage() {
cat <<EOF
Usage:
  $0 install               # Install & setup servis (sshd + web server)
  $0 install --boot        # Install + aktifkan auto-start (termux-boot)
  $0 start                 # Start semua servis
  $0 stop                  # Stop semua servis
  $0 status                # Cek status servis
  $0 sshd <start|stop|status|enable>
  $0 web <start|stop|status>
  $0 setup-password        # Atur password untuk login SSH via password
  $0 enable-boot           # Aktifkan servis otomatis saat Termux dibuka (termux-boot)
  $0 lan-info              # Info IP lokal untuk akses dari LAN
  $0 help

Note: Jalankan script ini di dalam Termux.
EOF
}

deps() {
    info "Memeriksa dependensi..."
    local missing=()
    for cmd in pkg ssh-keygen passwd python3 sv; do
        if ! command -v "$cmd" &>/dev/null; then
            missing+=("$cmd")
        fi
    done
    if [[ ${#missing[@]} -eq 0 ]]; then
        info "Semua dependensi tersedia: pkg ssh-keygen passwd python3 sv"
        return 0
    fi
    warn "Dependensi belum ada:"
    for m in "${missing[@]}"; do
        echo "  - $m"
    done
    info "Jalankan: pkg update && pkg install -y openssh termux-services python3"
    info "Lalu install ulang script: ${0} install"
}

WEB_ROOT="${HOME}/termux-server-webroot"
WEB_PORT=8080
SSHD_PORT=8022


ensure_termux() {
    if [[ ! -d "${HOME}/.termux" ]]; then
        error "Script ini hanya bisa dijalankan di dalam Termux."
        exit 1
    fi
}

check_cmd() {
    if ! command -v "$1" &>/dev/null; then
        error "Perintah '$1' tidak ditemukan. Jalankan 'install' dulu."
        exit 1
    fi
}

install_sshd() {
    info "Menginstal & mengkonfigurasi SSH server..."
    pkg update -y
    pkg install -y openssh termux-services

    if [[ ! -f "${HOME}/.ssh/id_rsa" ]]; then
        info "Membuat SSH key pair (termux)..."
        mkdir -p "${HOME}/.ssh"
        chmod 700 "${HOME}/.ssh"
        ssh-keygen -t rsa -b 2048 -f "${HOME}/.ssh/id_rsa" -N "" -q
        cp "${HOME}/.ssh/id_rsa.pub" "${HOME}/.ssh/authorized_keys"
        chmod 600 "${HOME}/.ssh/authorized_keys"
        chmod 600 "${HOME}/.ssh/id_rsa"
        info "Password sudah kosong (tanpa password)."
    else
        info "SSH key sudah ada, skip pembuatan."
    fi

    echo "${SSHD_PORT}" > "${HOME}/.sshd_port" 2>/dev/null || true
    info "Setup sshd selesai."
}

setup_password() {
    info "Atur password untuk login SSH via password..."
    check_cmd passwd
    info "Jika lupa, jalankan lagi nanti untuk ubah password."
    passwd
    info "Password diset. Cara login:"
    info "  ssh -p ${SSHD_PORT} user@localhost"
    info "  (gunakan username Termux atau user yang sesuai)"
}

enable_boot() {
    info "Aktifkan auto-start servis saat Termux dibuka (termux-boot)..."
    check_cmd termux-boot
    if [[ ! -d "${HOME}/.termux/boot" ]]; then
        mkdir -p "${HOME}/.termux/boot"
    fi
    cat > "${HOME}/.termux/boot/termux-server.sh" <<'BOOT'
#!/data/data/com.termux/files/usr/bin/bash
# Auto-start servis Termux server
if command -v sv &>/dev/null && [[ -f "${HOME}/.sshd_port" ]]; then
    sv start sshd 2>/dev/null
fi
if command -v python3 &>/dev/null && [[ -f "${HOME}/termux-server-webroot/index.html" ]]; then
    cd "${HOME}/termux-server-webroot"
    nohup python3 -m http.server 8080 --bind 0.0.0.0 > "${HOME}/.termux-web.log" 2>&1 &
fi
BOOT
    chmod +x "${HOME}/.termux/boot/termux-server.sh"
    info "File boot dibuat: ${HOME}/.termux/boot/termux-server.sh"
    info "Servis akan jalan otomatis setelah Termux dibuka / setelah booting aplikasi."
    info "Catatan: Termux harus dijalankan minimal sekali setelah install supaya termux-boot aktif."
}

install_web() {
    info "Menyiapkan web server sederhana..."
    mkdir -p "${WEB_ROOT}"
    cat > "${WEB_ROOT}/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Termux Server</title>
  <style>
    body { font-family: sans-serif; text-align: center; margin-top: 60px; }
    h1 { color: #0d6efd; }
  </style>
</head>
<body>
  <h1>Termux Server</h1>
  <p>Web server berjalan di Termux.</p>
  <hr>
  <p>Ubah file di <code>${WEB_ROOT}</code> sesuai kebutuhan.</p>
</body>
</html>
HTML
    info "Web root: ${WEB_ROOT}"
}

install() {
    ensure_termux
    local with_boot=false
    if [[ "${1:-}" == "--boot" ]]; then
        with_boot=true
    fi
    info "Menginstal servis termux-server (sshd + web)..."
    install_sshd
    install_web
    termux-setup-storage 2>/dev/null || warn "termux-setup-storage gagal, lanjutkan saja."
    info "Install selesai."
    if $with_boot; then
        enable_boot || warn "gagal mengaktifkan boot"
    fi
    info "Setelah install, jalankan: ${0} start"
    if $with_boot; then
        info "Auto-start (termux-boot) sudah diaktifkan."
    fi
    info ""
    info "Akses lokal:"
    info "  SSH : ssh -p ${SSHD_PORT} user@localhost (key di ~/.ssh/id_rsa atau password setelah setup-password)"
    info "  Web : http://localhost:${WEB_PORT}"
    info ""
    info "Cek dependensi: ${0} deps"
    info "Kalau mau akses dari LAN, jalankan: ${0} lan-info"
}

start_sshd() {
    check_cmd sv
    info "Menyalakan sshd..."
    sv start sshd || warn "sshd mungkin belum berjalan atau gagal start."
    if [[ -f "${HOME}/.sshd_port" ]]; then
        info "SSHD port: $(cat "${HOME}/.sshd_port")"
    else
        info "SSHD port: ${SSHD_PORT}"
    fi
}

stop_sshd() {
    check_cmd sv
    info "Mematikan sshd..."
    sv stop sshd || warn "sshd gagal dihentikan."
}

status_sshd() {
    check_cmd sv
    sv status sshd || echo "sshd not running"
}

lan_info() {
    info "Akses SSH dari LAN (jaringan lokal)..."
    local ip=""
    ip=$(ip addr show 2>/dev/null | grep -oP 'inet \K[\d.]+' | grep -v '127.0.0.1' | head -n 1) || true
    if [[ -z "${ip}" ]]; then
        ip=$(ifconfig 2>/dev/null | awk '/inet / {print $2}' | grep -v '127.0.0.1' | head -n 1) || true
    fi
    if [[ -z "${ip}" ]]; then
        warn "Tidak bisa otomatis dapat IP. Cek manual dengan 'ip addr' atau 'ifconfig'."
        info "Contoh akses dari device lain: ssh -p ${SSHD_PORT} user@<IP-TERMUX>"
        return 0
    fi
    info "IP lokal Termux: ${ip}"
    info "Port SSH: ${SSHD_PORT}"
    info ""
    info "Dari device lain di jaringan yang sama, akses dengan:"
    info "  ssh -p ${SSHD_PORT} user@${ip}"
    info ""
    info "Ganti 'user' dengan username Termux, dan '-p ${SSHD_PORT}' wajib karena bukan port 22."
    info "Kalau pakai key, biarkan begitu saja; kalau pakai password, ketik password saat diminta."
}

enable_sshd() {
    check_cmd sv
    info "Mengaktifkan sshd agar start otomatis..."
    sv enable sshd || warn "gagal meng-enable sshd"
}

start_web() {
    check_cmd python3
    info "Menjalankan web server di http://localhost:${WEB_PORT}..."
    cd "${WEB_ROOT}"
    nohup python3 -m http.server "${WEB_PORT}" --bind 0.0.0.0 > "${HOME}/.termux-web.log" 2>&1 &
    WEB_PID=$!
    echo "${WEB_PID}" > "${HOME}/.termux-web.pid" 2>/dev/null || true
    info "Web server berjalan (PID ${WEB_PID})."
    info "Web root: ${WEB_ROOT}"
    info "Log: ${HOME}/.termux-web.log"
}

stop_web() {
    if [[ -f "${HOME}/.termux-web.pid" ]]; then
        WEB_PID=$(cat "${HOME}/.termux-web.pid")
        if kill -0 "${WEB_PID}" 2>/dev/null; then
            kill "${WEB_PID}" 2>/dev/null || warn "gagal kill web server"
            rm -f "${HOME}/.termux-web.pid"
            info "Web server dimatikan (PID ${WEB_PID})."
        else
            warn "Web server PID tidak aktif, membersihkan file PID."
            rm -f "${HOME}/.termux-web.pid"
        fi
    else
        warn "Web server PID tidak ditemukan."
    fi
}

status_web() {
    if [[ -f "${HOME}/.termux-web.pid" ]]; then
        WEB_PID=$(cat "${HOME}/.termux-web.pid")
        if kill -0 "${WEB_PID}" 2>/dev/null; then
            echo "Web server berjalan (PID ${WEB_PID})"
        else
            echo "Web server PID ada tapi tidak aktif."
        fi
    else
        echo "Web server tidak berjalan / belum start."
    fi
}

start() {
    ensure_termux
    start_sshd
    start_web
    info "Semua servis berhasil dijalankan."
}

stop() {
    ensure_termux
    stop_sshd
    stop_web
    info "Semua servis dimatikan."
}

status() {
    ensure_termux
    echo "=== SSHD ==="
    status_sshd || true
    echo ""
    echo "=== Web ==="
    status_web || true
}

case "${1:-help}" in
    install)
        install "${2:-}" ;;
    start)         start ;;
    stop)          stop ;;
    status)        status ;;
    sshd)
        sub="${2:-status}"
        case "${sub}" in
            start)   start_sshd ;;
            stop)    stop_sshd ;;
            status)  status_sshd ;;
            enable)  enable_sshd ;;
            *) usage ;;
        esac
        ;;
    web)
        sub="${2:-status}"
        case "${sub}" in
            start)   start_web ;;
            stop)    stop_web ;;
            status)  status_web ;;
            *) usage ;;
        esac
        ;;
    setup-password) setup_password ;;
    enable-boot)    enable_boot ;;
    help|"") usage ;;
    deps) deps ;;
    lan-info) lan_info ;;
    *)
        error "Perintah tidak dikenal: $*"
        usage
        ;;
esac
