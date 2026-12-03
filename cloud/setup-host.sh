#!/usr/bin/env bash
set -e

if [ "$(id -u)" -ne 0 ]; then
  echo "Запускайте через sudo: sudo bash $0"
  exit 1
fi

modprobe binder_linux devices="binder,hwbinder,vndbinder" 2>/dev/null \
  || echo "WARN: binder_linux не загрузился — нужен Ubuntu с linux-modules-extra"

if [ ! -e /dev/binder ]; then
  mkdir -p /dev/binderfs
  mount -t binder binder /dev/binderfs 2>/dev/null \
    || echo "WARN: binderfs не смонтирован"
fi

ls -la /dev/binder* /dev/hwbinder /dev/vndbinder 2>/dev/null || true

if command -v docker >/dev/null; then
  echo "Docker: OK"
else
  echo "Docker не найден — установите: curl -fsSL https://get.docker.com | sh"
fi

echo "Готово. Запуск: cd cloud && docker compose up -d --build"
