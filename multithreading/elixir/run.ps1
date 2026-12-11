#  Запуск Elixir-программы.
#  Пример:  .\run.ps1
#
#  Компиляция в .exs не нужна: elixir выполняет скрипт напрямую.
#  Если рядом лежит input.txt — данные подаются на стандартный ввод.

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
Set-Location -LiteralPath $root

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$input = Join-Path $root 'input.txt'
if (Test-Path $input) {
    Get-Content $input | elixir main.exs
} else {
    elixir main.exs
}

exit $LASTEXITCODE
