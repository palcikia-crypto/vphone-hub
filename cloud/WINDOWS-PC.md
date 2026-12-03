# Вариант Б на своём Windows-ПК — бесплатно, с GPU, Google Play работает

Ваш ПК = облачная машина, телефон = пульт. Ничего арендовать не нужно.

## Что получится

- Полноценный Android **с входом в Google-аккаунт и Google Play** (эмулятор
  с образом Google Play сертифицирован — магазин работает).
- Игры считают видеокарта и процессор ПК; телефон только показывает картинку.
- Задержка по Wi-Fi 5 ГГц: ~5–15 мс. Через интернет — поставьте Tailscale
  на ПК и телефон.

## Установка (один раз)

1. Установите [Android Studio](https://developer.android.com/studio) (или хотя
   бы его SDK). В **Device Manager** создайте устройство (например, Pixel 6) —
   обязательно выберите системный образ с пометкой **Google Play**.
2. Установите стриминг-сервер [Sunshine](https://www.lizardbyte.dev/projects/sunshine/)
   (дальше — script `cloud/setup-gaming-pc.ps1` может сделать шаги 1–3 сам).
3. Запустите эмулятор и Sunshine.

Или автоматически через PowerShell (от администратора):

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\cloud\setup-gaming-pc.ps1
```

Скрипт ставит Sunshine, проверяет наличие Android SDK/эмулятора, создаёт AVD
`VPhoneGaming` с образом Google Play и выводит дальше шаги.

## Подключение телефона

1. Установите **Moonlight** (Google Play / F-Droid).
2. ПК и телефон — в одну Wi-Fi сеть (или оба в Tailscale).
3. В Moonlight выберите ПК → войдите PIN-кодом → запускайте «VPhoneGaming».
4. Внутри Android войдите в свой Google-аккаунт → качайте игры из Play.

## Если ПК выключен / далеко

- Это та же схема, что с арендой (`cloud/CLOUD-PC.md`), просто «железом»
  выступает ваш ПК. Аренда имеет смысл только когда своего ПК нет под рукой.
