# Сборка и запуск программ раздела «Многопоточность»

Все команды выполняются в **командной строке cmd.exe** (в PowerShell оператор `<`
не работает). Каждая программа читает данные со стандартного ввода, поэтому
запуск — через `< input.txt`.

Каталоги задач:

| Язык | Каталог |
|---|---|
| Ada | `C:\it_npl\NL\multithreading\ada` |
| D | `C:\it_npl\NL\multithreading\D` |
| Elixir | `C:\it_npl\NL\multithreading\elixir` |
| Kotlin | `C:\it_npl\NL\multithreading\kotlin` |

---

## 1. Ada — `main.adb`

`gnatmake` в этом наборе GNAT не работает (не находит `gcc`), поэтому сборка
выполняется теми же шагами вручную: компиляция → `gnatbind` → компиляция
привязки → компоновка.

```bat
cd /d C:\it_npl\NL\multithreading\ada

set "PATH=C:\Users\aptem\AppData\Local\lab-toolchains\gnat-x86_64-windows64-16.1.0-1\bin;%PATH%"
set "TEMP=%CD%\.tmp"
set "TMP=%CD%\.tmp"
if not exist .tmp mkdir .tmp

gcc -c main.adb
gnatbind main.ali
gcc -c -IC:\Users\aptem\AppData\Local\lab-toolchains\gnat-x86_64-windows64-16.1.0-1\lib\gcc\x86_64-w64-mingw32\16.1.0\adainclude b~main.adb
gcc -o main.exe main.o b~main.o -LC:\Users\aptem\AppData\Local\lab-toolchains\gnat-x86_64-windows64-16.1.0-1\lib\gcc\x86_64-w64-mingw32\16.1.0\adalib -lgnarl -lgnat -lws2_32

main.exe < input.txt
```

Важно:

* Каждая строка — отдельная команда. Не склеивайте строку
  `if not exist .tmp mkdir .tmp` с последующими через `&&`: если каталог уже
  существует, cmd пропустит всю оставшуюся цепочку.
* `set "TEMP=%CD%\.tmp"` обязателен: gcc не может создавать временные файлы в
  `C:\temp` и в профиле пользователя.
* `-lgnarl` — библиотека задач Ada, без неё компоновка падает на
  `system__tasking__*`.
* Переменные `PATH/TEMP/TMP` действуют только в текущем окне cmd.

Формат `input.txt`: число бюджетов, затем для каждого — начальная сумма,
количество операций и сами операции.

Ожидаемый вывод на текущем `input.txt`:

```
Параллельный расчёт остатков по бюджетам (Ada)
Итоговые остатки:
  Бюджет 1: 925
  Бюджет 2: 400
```

---

## 2. D — `main.d`

```bat
cd /d C:\it_npl\NL\multithreading\D
dmd -O main.d
main.exe < input.txt
```

Компилятор сам создаёт `main.exe` (и `main.obj`). Не используйте
`-of=main` — получится файл без расширения, и Windows его не запустит.

Формат `input.txt`: `N`, затем N строк по N чисел матрицы, затем `K` — размер
блока.

Ожидаемый вывод:

```
Группа 1: блок 2x2 встречается 4 раз(а): (0, 0) (0, 2) (2, 0) (2, 2)
Группа 2: блок 2x2 встречается 2 раз(а): (0, 1) (2, 1)
Группа 3: блок 2x2 встречается 2 раз(а): (1, 0) (1, 2)
```

---

## 3. Elixir — `main.exs`

Компилировать не нужно, `elixir` выполняет скрипт напрямую:

```bat
cd /d C:\it_npl\NL\multithreading\elixir
elixir main.exs < input.txt
```

Формат `input.txt`: одно число — количество строк треугольника Паскаля.

Ожидаемый вывод при `input.txt` = `5`:

```
Треугольник Паскаля (5 строк):
 0: 1
 1: 1 1
 2: 1 2 1
 3: 1 3 3 1
 4: 1 4 6 4 1
```

---

## 4. Kotlin — `main.kt`

```bat
chcp 65001
cd /d C:\it_npl\NL\multithreading\kotlin
kotlinc main.kt -include-runtime -d route-lengths.jar
java -Dstdout.encoding=UTF-8 -Dstdin.encoding=UTF-8 -jar route-lengths.jar < input.txt
```

Важно:

* `chcp 65001` включает UTF-8 в консоли — иначе кириллица в названиях маршрутов
  выводится «кракозябрами».
* `-Dstdout.encoding=UTF-8` и `-Dstdin.encoding=UTF-8` задают кодировку
  потоков Java; без них также возможны искажения.
* `-include-runtime` встраивает стандартную библиотеку Kotlin в jar, поэтому
  запуск идёт через `java -jar` без дополнительных путей к классам.

Формат `input.txt`: число маршрутов, затем для каждого — имя, количество точек
и координаты точек по одной паре в строке.

Ожидаемый вывод:

```
Длины маршрутов (сумма евклидовых расстояний между точками):
  Северный                   12.000
  Южный                      17.000
  Кольцевой                   5.831
```

---

## Примечание для PowerShell

Если запускать из PowerShell, перенаправление `<` недоступно. Используйте
конвейер или вызов cmd:

```powershell
Get-Content input.txt | java '-Dstdout.encoding=UTF-8' -jar route-lengths.jar
cmd /c "main.exe < input.txt"
```
