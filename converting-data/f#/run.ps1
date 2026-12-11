# Запуск F#-программы с локальными служебными папками.
# Нужен, если dotnet не может создать C:\Users\<user>\.dotnet
# (например, в ограниченном окружении или при запрете записи в профиль).

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot

$env:DOTNET_CLI_HOME = Join-Path $root ".dotnet-home"
$env:NUGET_PACKAGES = Join-Path $root ".nuget-packages"
$env:DOTNET_SKIP_FIRST_TIME_EXPERIENCE = "1"
$env:DOTNET_NOLOGO = "1"

New-Item -ItemType Directory -Force $env:DOTNET_CLI_HOME | Out-Null
New-Item -ItemType Directory -Force $env:NUGET_PACKAGES | Out-Null

Push-Location $root
try {
    dotnet run -c Release
}
finally {
    Pop-Location
}
