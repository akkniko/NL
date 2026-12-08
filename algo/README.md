# algo — Haskell, OCaml, Prolog и Scheme

Инструкция по сборке и запуску задач раздела «Алгоритмические задачи».
Сторонние библиотеки не используются — только стандартные средства языков.

## Установленные компиляторы и интерпретаторы

| Язык | Версия | Каталог |
|---|---|---|
| GHC (Haskell) | 9.14.2 | `C:\Users\aptem\AppData\Local\lab-toolchains\ghc-9.14.2\bin` |
| OCaml | 5.4.1 | `C:\Users\aptem\AppData\Local\lab-toolchains\ocaml-5.4.1\ucrt64\bin` |
| SWI-Prolog | 11.1.1 | `C:\Users\aptem\AppData\Local\lab-toolchains\swipl-11.1.1\bin` |
| Racket (Scheme) | 9.3 | `C:\Users\aptem\AppData\Local\lab-toolchains\racket-9.3` |

Все каталоги добавлены в `PATH` пользователя. Для OCaml также задана переменная
`OCAMLLIB`:

```
OCAMLLIB = C:\Users\aptem\AppData\Local\lab-toolchains\ocaml-5.4.1\ucrt64\lib\ocaml
```

**После установки перезапустите терминал (или IDE).** Проверка:

```
ghc --version
ocamlc -version
swipl --version
racket --version
```

Должно вывести `9.14.2`, `5.4.1`, `11.1.1` и `Racket v9.3`.

## Важно про PowerShell

В PowerShell оператор перенаправления `<` не работает (зарезервирован).
Вместо `program.exe < input.txt` используйте одно из двух:

```
Get-Content input.txt | .\program.exe
cmd /c "program.exe < input.txt"
```

Также в PowerShell программу из текущего каталога нужно запускать с `.\`
(`.\knight.exe`, `.\determinant.exe`), иначе PowerShell ищет её в `PATH`.
Для `swipl` и `racket` префикс `.\` не нужен — они берутся из `PATH`.

## 2.1. Haskell — обход шахматной доски конём

Файл: `algo/haskell/Main.hs`.

Программа читает из stdin три целых числа: `N строка столбец` (нумерация с 1)
и ищет обход доски `N x N` конём. Используется поиск с возвратом, кандидаты
упорядочиваются по эвристике Варнсдорфа.

Сборка (PowerShell):

```
cd algo\haskell

# GHC и его линкер (llvm-windres) создают временные файлы в %TEMP%.
# В ограниченном окружении системный %TEMP% недоступен, поэтому
# на время сборки переключаем его на папку внутри проекта:
New-Item -ItemType Directory -Force .tmp | Out-Null
$env:TEMP = "$PWD\.tmp"
$env:TMP = "$PWD\.tmp"

ghc -O2 Main.hs -o knight.exe
```

Запуск:

```
Get-Content input.txt | .\knight.exe
# или
cmd /c "knight.exe < input.txt"
```

Пример `input.txt`:

```
8 1 1
```

Фрагмент вывода:

```
Обход доски 8x8 из клетки (1, 1):
1. (1, 1)
2. (2, 3)
...
64. (7, 6)
```

Если обхода не существует (например, доска 3x3), программа печатает
`Обход не найден.` и завершается с кодом 1.

## 2.2. OCaml — определитель матрицы

Файл: `algo/ocaml/main.ml`.

Программа читает размер матрицы `N` и `N*N` целых чисел, затем рекурсивно
вычисляет определитель разложением по первой строке (формула Лапласа).

Сборка и запуск:

```
cd algo\ocaml
ocamlc -o determinant.exe main.ml

Get-Content input.txt | .\determinant.exe
# или
cmd /c "determinant.exe < input.txt"
```

Пример `input.txt`:

```
3
2 1 3
0 4 5
1 0 6
```

Вывод:

```
Определитель матрицы 3x3: 41
```

Без компиляции (интерпретатор):

```
Get-Content input.txt | ocaml main.ml
```

Для работы `ocamlc`/`ocaml` должна быть задана `OCAMLLIB` (см. выше) —
она уже прописана в профиле пользователя.

## 2.3. Prolog — проверка списка на палиндром

Файл: `algo/prolog/main.pro`.

Предикат `palindrome/1` рекурсивно сравнивает первый и последний элементы
списка, без встроенной функции разворота. Пустой список и список из одного
элемента считаются палиндромами.

Ввод — список Prolog, обязательно с точкой в конце: `[1,2,3,2,1].`

Запуск:

```
cd algo\prolog

Get-Content input.txt | swipl -q -s main.pro -g main -t halt
# или
cmd /c "swipl -q -s main.pro -g main -t halt < input.txt"
```

Вывод: `true` или `false`. При некорректном вводе — сообщение в stderr и
код возврата 1.

Примеры:

| Ввод | Вывод |
|---|---|
| `[1,2,3,2,1].` | `true` |
| `[1,2,3].` | `false` |
| `[].` | `true` |
| `[7].` | `true` |
| `[1,2,a].` | `ERROR: list must contain integers only` |

## 2.4. Scheme — номер перестановки

Файл: `algo/scheme/main.scm`.

Программа рекурсивно вычисляет номер перестановки (с единицы) в
лексикографическом порядке: для каждой позиции считает число меньших
оставшихся элементов и умножает его на факториал числа оставшихся позиций.

Ввод — список Scheme в скобках: `(2 1 3)`.

Запуск:

```
cd algo\scheme

Get-Content input.txt | racket main.scm
# или
cmd /c "racket main.scm < input.txt"
```

Примеры:

| Ввод | Вывод |
|---|---|
| `(1 2 3)` | `1` |
| `(2 1 3)` | `3` |
| `(3 2 1)` | `6` |
| `()` | `1` |
| `(1 1 2)` | `ERROR: elements must be distinct` |

## Примечания

* Ошибка GHC `CreateDirectory ... permission denied` означает, что системный
  `%TEMP%` недоступен для записи в текущем окружении. Лечится переменными
  `TEMP`/`TMP`, указывающими на папку внутри проекта (см. блок сборки выше).
  В обычном (неограниченном) терминале это не требуется.
* В корневом `README.md` каталог OCaml указан как `algo/ocalm`, фактически
  используется `algo/ocaml` — это опечатка в плане.
* Если в `cmd.exe` вместо русского текста видны «кракозябры», выполните
  `chcp 65001` (UTF-8) перед запуском программы.
* Размер доски в Haskell ограничен 12; на 8x8–12x12 обход находится мгновенно.
* Prolog-ввод должен заканчиваться точкой, Scheme-ввод — быть списком в
  круглых скобках; иначе интерпретатор ждёт продолжения ввода.
