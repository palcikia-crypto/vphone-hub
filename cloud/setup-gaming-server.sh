#!/usr/bin/env bash
# Развёртывание облачного игрового Android на Ubuntu 22.04 (Vast.ai/Paperspace).
# Ставит: Android SDK + эмулятор (образ с Google Play), Sunshine, Tailscale.
# Запуск: sudo bash cloud/setup-gaming-server.sh
set -e

if [ "$(id -u)" -ne 0 ]; then
  echo "Запускайте через sudo"
  exit 1
fi

echo "[1/5] Пакеты"
apt-get update -qq
apt-get install -y openjdk-17-jdk unzip wget fuse libvulkan1 \
  libpulse0 pulseaudio dbus-x11 mesa-utils

echo "[2/5] Android SDK + эмулятор"
mkdir -p /opt/android-sdk/cmdline-tools
cd /opt/android-sdk/cmdline-tools
if [ ! -x latest/bin/sdkmanager ]; then
  wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -oq commandlinetools-linux-11076708_latest.zip
  mv cmdline-tools latest
fi
export ANDROID_HOME=/opt/android-sdk
yes | latest/bin/sdkmanager --licenses >/dev/null || true
latest/bin/sdkmanager "platform-tools" "emulator" \
  "system-images;android-34;google_apis_playstore;x86_64"

echo "  создаю AVD VPhoneGaming"
echo no | /opt/android-sdk/emulator/emulator -version >/dev/null
latest/bin/avdmanager create avd -n VPhoneGaming \
  -k "system-images;android-34;google_apis_playstore;x86_64" -d pixel_6 --force

cat >/usr/local/bin/vphone-start <<'EOF'
#!/usr/bin/env bash
export ANDROID_HOME=/opt/android-sdk
export QEMU_AUDIO_DRV=pulse
/opt/android-sdk/emulator/emulator -avd VPhoneGaming \
  -gpu host -no-window -no-boot-anim \
  -memory 4096 -cores 4 &
echo "Эмулятор запускается; стрим через Sunshine/Moonlight, хост: этот сервер"
EOF
chmod +x /usr/local/bin/vphone-start

echo "[3/5] Sunshine (стриминг-сервер)"
cd /tmp
if [ -z "$(ls sunshine*.deb 2>/dev/null)" ]; then
  wget -qO sunshine.deb https://github.com/LizardByte/Sunshine/releases/latest/download/sunshine-ubuntu-22.04-amd64.deb
fi
apt-get install -y ./sunshine.deb || {
  echo "WARN: .deb не установился — поставьте Sunshine вручную: https://docs.lizardbyte.dev/projects/sunshine/"
}

echo "[4/5] Tailscale (доступ без открытых портов)"
curl -fsSL https://tailscale.com/install.sh | sh
echo "  ВАЖНО: выполните 'tailscale up' и откройте ссылку для входа."

echo "[5/5] Автозапуск эмулятора как сервис"
cat >/etc/systemd/system/vphone-emulator.service <<EOF
[Unit]
Description=VPhone cloud Android emulator
After=network.target

[Service]
ExecStart=/usr/local/bin/vphone-start
Restart=on-failure
User=root
Environment=HOME=/root

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now vphone-emulator || echo "WARN: эмулятор можно запустить вручную: vphone-start"

echo
echo "ГОТОВО. Дальше:"
echo "  1) tailscale up            — привязать сервер к вашей сети"
echo "  2) откройте http://<IP>:47990 — настройте Sunshine (логин/пароль)"
echo "  3) на телефоне: Moonlight + Tailscale -> подключитесь и играйте"
echo "  4) Google-аккаунт входите внутри Android на сервере"
