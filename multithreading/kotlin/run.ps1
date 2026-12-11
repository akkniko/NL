#  Сборка и запуск Kotlin-программы.
#  Пример:  .\run.ps1
#
#  Если jar ещё не собран — собирает его через kotlinc.
#  Вывод в UTF-8, иначе кириллица в названиях маршрутов ломается в консоли.

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
Set-Location -LiteralPath $root

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$env:JAVA_TOOL_OPTIONS = $null

$jar = Join-Path $root 'route-lengths.jar'

if (-not (Test-Path $jar)) {
    Write-Host '==> сборка route-lengths.jar'
    kotlinc main.kt -include-runtime -d route-lengths.jar
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Ошибка сборки Kotlin' -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

$input = Join-Path $root 'input.txt'
if (Test-Path $input) {
    Get-Content $input | java '-Dstdout.encoding=UTF-8' '-Dstdin.encoding=UTF-8' -jar route-lengths.jar
} else {
    java '-Dstdout.encoding=UTF-8' '-Dstdin.encoding=UTF-8' -jar route-lengths.jar
}

exit $LASTEXITCODE
