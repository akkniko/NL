#  Установка Swift на Windows и сборка main.swift.
#
#  Swift для Windows требует:
#    * Visual Studio 2022 с компонентом "Desktop development with C++"
#      (MSVC + Windows 11 SDK 10.0.22621);
#    * Swift toolchain 6.x с swift.org.
#  Оба пакета ставятся только с правами администратора.
#
#  Если swiftc уже установлен — скрипт сразу собирает и запускает main.swift.
#  Если нет — проверяет права и либо запускает winget, либо печатает команды.

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
Set-Location -LiteralPath $root

$swiftc = Get-Command swiftc.exe -ErrorAction SilentlyContinue

if ($swiftc) {
    Write-Host "==> найден $($swiftc.Source)"
    Write-Host '==> сборка geojson.exe'
    swiftc main.swift -o geojson.exe
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if (Test-Path 'input.tsv') {
        .\geojson.exe
        exit $LASTEXITCODE
    }
    Write-Host 'Положите input.tsv рядом и запустите .\geojson.exe' -ForegroundColor Yellow
    exit 0
}

Write-Host 'swiftc не найден — нужна установка инструментов Swift.' -ForegroundColor Yellow

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)

$installVs = 'winget install --id Microsoft.VisualStudio.2022.Community --exact --force --custom "--add Microsoft.VisualStudio.Component.Windows11SDK.22621 --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64" --source winget'
$installSwift = 'winget install --id Swift.Toolchain -e --source winget'

Write-Host ''
Write-Host 'Шаги установки (в PowerShell от администратора):' -ForegroundColor Cyan
Write-Host "  1) $installVs"
Write-Host "  2) $installSwift"
Write-Host '  3) закрыть и открыть терминал заново (обновится PATH)'
Write-Host '  4) .\setup-swift.ps1'

if (-not $isAdmin) {
    Write-Host ''
    Write-Host 'Текущая учётная запись не входит в группу администраторов:' -ForegroundColor Yellow
    Write-Host 'установка из этого сеанса невозможна, нужен вход под администратором.'
    exit 1
}

Write-Host ''
$answer = Read-Host 'Установить сейчас? Это займёт несколько ГБ и время (y/N)'
if ($answer -notmatch '^(y|Y|д|Д)') {
    Write-Host 'Отменено.'
    exit 1
}

winget install --id Microsoft.VisualStudio.2022.Community --exact --force --custom "--add Microsoft.VisualStudio.Component.Windows11SDK.22621 --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64" --source winget --accept-package-agreements --accept-source-agreements
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

winget install --id Swift.Toolchain -e --source winget --accept-package-agreements --accept-source-agreements
exit $LASTEXITCODE
