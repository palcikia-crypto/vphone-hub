# VPhone: игровой облачный Android на своём Windows-ПК.
# Телефон (Moonlight) подключается к ПК (Sunshine) и управляет Android.
# Запуск: PowerShell от администратора: .\cloud\setup-gaming-pc.ps1
#Requires -RunAsAdministrator

$ErrorActionPreference = "Stop"

Write-Host "[1/4] Sunshine (стриминг-сервер)" -ForegroundColor Cyan
if (-not (Get-Command sunshine -ErrorAction SilentlyContinue)) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget install --id LizardByte.Sunshine -e --accept-source-agreements --accept-package-agreements
    } else {
        Write-Warning "winget не найден — установите Sunshine вручную: https://www.lizardbyte.dev/projects/sunshine/"
    }
} else {
    Write-Host "  Sunshine уже установлен"
}

Write-Host "[2/4] Поиск Android SDK / эмулятора" -ForegroundColor Cyan
$sdkCandidates = @(
    "$env:LOCALAPPDATA\Android\Sdk",
    "$env:ANDROID_HOME",
    "$env:ANDROID_SDK_ROOT"
) | Where-Object { $_ -and (Test-Path "$_\emulator\emulator.exe") }

if (-not $sdkCandidates) {
    Write-Warning @"


Android SDK не найден. Установите Android Studio (https://developer.android.com/studio),
в SDK Manager отметьте: Android SDK Platform-Tools, Emulator,
System Image 'Google Play' (API 34, x86_64). Затем запустите скрипт снова.
После установки пропустите шаги 3-4 и создайте AVD вручную в Device Manager
(обязательно образ с пометкой Google Play).
"@
} else {
    $sdk = $sdkCandidates[0]
    Write-Host "  SDK найден: $sdk"

    Write-Host "[3/4] Создание AVD VPhoneGaming (образ Google Play)" -ForegroundColor Cyan
    $avdHome = "$env:USERPROFILE\.android\avd"
    $avdDir = Get-ChildItem $avdHome -Filter "VPhoneGaming*" -Directory -ErrorAction SilentlyContinue
    if ($avdDir) {
        Write-Host "  AVD уже существует"
    } else {
        $sysImages = Get-ChildItem "$sdk\system-images" -Recurse -Directory -Filter "x86_64" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match "google_apis_playstore" }
        if (-not $sysImages) {
            Write-Warning "Образ google_apis_playstore не найден. Скачайте его в SDK Manager (вкладка 'SDK Platforms' -> Show Package Details -> Google Play system image) и перезапустите скрипт."
        } else {
            $imgRel = ($sysImages[0].FullName.Substring($sdk.Length + 1)) -replace '\\', ';'
            & "$sdk\cmdline-tools\latest\bin\avdmanager.bat" create avd -n VPhoneGaming -k "system-images;$imgRel" -d pixel_6 --force
            Write-Host "  AVD создан: $imgRel"
        }
    }

    Write-Host "[4/4] Ярлык запуска vphone-gaming" -ForegroundColor Cyan
    $bat = "$env:USERPROFILE\Desktop\vphone-gaming.bat"
    @"
@echo off
set ANDROID_SDK_ROOT=$sdk
start "" "$sdk\emulator\emulator.exe" -avd VPhoneGaming -gpu host -memory 4096 -cores 4
start "" "$env:ProgramFiles\Sunshine\sunshine.exe" 2>nul
"@ | Out-File -Encoding ascii $bat
    Write-Host "  Создан ярлык на рабочем столе: vphone-gaming.bat"
}

Write-Host @"

=== Готово. Как играть ===
1. Запустите эмулятор (ярлык vphone-gaming.bat или из Android Studio Device Manager)
2. Запустите Sunshine -> откройте https://localhost:47990 и задайте логин/пароль
3. На телефоне: установите Moonlight (Google Play/F-Droid)
4. ПК и телефон в одной Wi-Fi сети (или оба в Tailscale)
5. Moonlight -> выберите ПК -> введите PIN -> играйте
6. Внутри Android войдите в свой Google-аккаунт: работает Play Store
"@ -ForegroundColor Green
