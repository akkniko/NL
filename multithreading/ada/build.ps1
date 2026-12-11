#  Сборка main.adb без gnatmake.
#
#  В установленном наборе GNAT (16.1.0) gnatmake/gnatlink не могут найти gcc:
#  их функция поиска исполняемых файлов не находит даже C:\Windows\System32\cmd.exe.
#  Поэтому здесь выполняется тот же самый трёхшаговый процесс вручную:
#    gcc -c main.adb          (компиляция)
#    gnatbind main.ali        (генерация b~main.adb и привязка)
#    gcc -c b~main.adb        (компиляция привязки)
#    gcc -o main.exe ...      (компоновка с библиотеками libgnarl/libgnat)
#
#  Запуск:  ./build.ps1
#  Затем:   ./main.exe

$ErrorActionPreference = 'Stop'

$root = 'C:\Users\aptem\AppData\Local\lab-toolchains\gnat-x86_64-windows64-16.1.0-1'
$bin  = Join-Path $root 'bin'
$lib  = Join-Path $root 'lib\gcc\x86_64-w64-mingw32\16.1.0\adalib'
$inc  = Join-Path $root 'lib\gcc\x86_64-w64-mingw32\16.1.0\adainclude'

if (-not (Test-Path (Join-Path $bin 'gcc.exe'))) {
    Write-Error "Не найден GNAT по пути $root"
}

$env:PATH = "$bin;" + $env:PATH
Set-Location -LiteralPath $PSScriptRoot

#  gcc создаёт временные файлы в %TEMP%; в этой среде запись в C:\temp и в
#  профиль запрещена ("Cannot create temporary file ... Permission denied"),
#  поэтому на время сборки перенаправляем временный каталог внутрь проекта.
$tmp = Join-Path $PSScriptRoot '.tmp'
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$env:TEMP = $tmp
$env:TMP  = $tmp

function Invoke-Step([string]$Title, [scriptblock]$Action) {
    Write-Host "==> $Title"
    & $Action
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Ошибка на шаге: $Title" -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

Invoke-Step 'компиляция main.adb'          { gcc -c main.adb }
Invoke-Step 'привязка (gnatbind)'          { gnatbind main.ali }
Invoke-Step 'компиляция привязки'          { gcc -c -I"$inc" 'b~main.adb' }
Invoke-Step 'компоновка main.exe'          { gcc -o main.exe main.o 'b~main.o' -L"$lib" -lgnarl -lgnat -lws2_32 }

Write-Host 'Готово: main.exe' -ForegroundColor Green
