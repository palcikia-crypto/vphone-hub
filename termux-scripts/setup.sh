#!/data/data/com.termux/files/usr/bin/bash
set -e

pkg update -y && pkg upgrade -y
pkg install -y proot-distro python git openssl-tool

proot-distro install debian || echo "debian уже установлен"

mkdir -p ~/.termux
if ! grep -q '^allow-external-apps=true' ~/.termux/termux.properties 2>/dev/null; then
  echo 'allow-external-apps=true' >> ~/.termux/termux.properties
fi

echo "Готово. Запуск окружения: proot-distro login debian"
