#!/data/data/com.termux/files/usr/bin/bash
set -e

pkg update -y && pkg install -y proot-distro

proot-distro install ubuntu || echo "ubuntu уже установлен"

echo ""
echo "=== Ubuntu установлен на телефон ==="
echo "Вход:        proot-distro login ubuntu"
echo "Вход + обновление: proot-distro login ubuntu -- apt update -y"
echo "Выход из Linux: команда exit"
