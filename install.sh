#!/usr/bin/env bash
set -euo pipefail

THEME_NAME="persona3-reload"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="/usr/share/sddm/themes/${THEME_NAME}"
CONF_FILE="/etc/sddm.conf.d/zz-${THEME_NAME}.conf"

check_multimedia() {
    if command -v pacman >/dev/null 2>&1; then
        if ! pacman -Qi qt6-multimedia >/dev/null 2>&1; then
            echo "[!] Warning: qt6-multimedia not found — static poster assets/poster.jpg will be used."
            echo "    To enable video background (H.264), install:"
            echo "    sudo pacman -S qt6-multimedia qt6-multimedia-ffmpeg"
        elif ! pacman -Qi qt6-multimedia-ffmpeg >/dev/null 2>&1 && ! pacman -Qi qt6-multimedia-gstreamer >/dev/null 2>&1; then
            echo "[!] Warning: qt6-multimedia is installed without a backend (qt6-multimedia-ffmpeg or qt6-multimedia-gstreamer)."
            echo "    Recommended: sudo pacman -S qt6-multimedia-ffmpeg"
        fi
    fi
}

if [[ "${1:-}" == "--test" ]]; then
    check_multimedia
    echo "[*] Launching SDDM (Qt6) preview window..."
    if command -v sddm-greeter-qt6 >/dev/null 2>&1; then
        exec sddm-greeter-qt6 --test-mode --theme "${SCRIPT_DIR}"
    elif command -v sddm-greeter >/dev/null 2>&1; then
        exec sddm-greeter --test-mode --theme "${SCRIPT_DIR}"
    else
        echo "[!] sddm-greeter-qt6 / sddm-greeter not found. Install: sudo pacman -S sddm"
        exit 1
    fi
fi

check_multimedia
echo "[*] Installing ${THEME_NAME} to ${TARGET_DIR}..."
sudo mkdir -p "${TARGET_DIR}"
sudo rm -rf "${TARGET_DIR}/"*
sudo cp -r "${SCRIPT_DIR}/"* "${TARGET_DIR}/"
sudo chmod -R a+rX "${TARGET_DIR}"

echo "[*] Writing SDDM config to ${CONF_FILE}..."
sudo mkdir -p /etc/sddm.conf.d
sudo tee "${CONF_FILE}" >/dev/null <<EOF
[Theme]
Current=${THEME_NAME}
EOF

echo "[+] Done! Test without logging out:"
echo "    QSG_RHI_BACKEND=vulkan sddm-greeter-qt6 --test-mode --theme ${TARGET_DIR}"
echo "[i] If SDDM is not enabled yet:"
echo "    sudo systemctl enable sddm"
