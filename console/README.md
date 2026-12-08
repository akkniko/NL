# console — инструкция

Раздел «Ввод/вывод в консоль и файл»: Lua, Perl, Ruby и Nim.

## Установленные инструменты

| Язык | Версия | Каталог (добавлен в `PATH`) |
|---|---|---|
| Lua | 5.4.8 | `C:\Users\aptem\AppData\Local\lab-toolchains\lua-5.4.8` |
| Strawberry Perl | 5.42.3.1 | `...\lab-toolchains\strawberry-perl-5.42.3.1\perl\bin` |
| Ruby | 4.0.10 | `...\lab-toolchains\ruby-4.0.10\bin` |
| Nim | 2.4.2 | `...\lab-toolchains\nim-2.4.2\bin` |

`...` — это `C:\Users\aptem\AppData\Local\lab-toolchains`.

Дополнительно задана переменная `LIBRARY_PATH`:

```
C:\Users\aptem\AppData\Local\lab-toolchains\mingw-pthread
```

В ней лежит `libpthread.a`, который Nim подставляет при линковке (без этого
`nim c` падает с `cannot find -lpthread`).

**После установки перезапустите терминал.** Проверка:

```
lua -v
perl -v
ruby -v
nim -v
```

## 3.1. Lua — консольный редактор расписания

Файл: `console/lua/main.lua`. Данные — `schedule.txt` в текущем каталоге,
формат строки: `YYYY-MM-DD|HH:MM|описание`.

Команды:

```
add YYYY-MM-DD HH:MM описание
edit INDEX YYYY-MM-DD HH:MM описание
delete INDEX
list
help
quit
```

Запуск:

```
cd console\lua
lua main.lua
```

Или с готовым набором команд:

```
lua main.lua < commands.txt
```

При старте `schedule.txt` загружается (если есть), после каждого изменения и
при выходе сохраняется.

## 3.2. Perl — самые длинные строки файла

Файл: `console/perl/main.pl`. Читает `input.txt`, пишет отчёт в `report.txt`
и дублирует его в консоль.

```
cd console\perl
perl main.pl
```

Для каждой строки максимальной длины выводится:

```
Line 3 (length 17): Longest line here
```

Если несколько строк имеют одинаковую максимальную длину, выводятся все.
Длина считается в символах Unicode, а не в байтах. Файлы читаются и пишутся
в UTF-8.

## 3.3. Ruby — среднее арифметическое

Файл: `console/ruby/main.rb`. Запрашивает имя и три целых числа, проверяет
диапазон 0–100, считает среднее и сохраняет отчёт в `report.txt`.

```
cd console\ruby
ruby main.rb

# или из файла:
ruby main.rb < input.txt
```

Пример `input.txt`:

```
Иван Петров
5
4
3
```

Вывод:

```
Student: Иван Петров
Marks: 5, 4, 3
Average: 4.00
```

## 3.4. Nim — извлечение записи по идентификатору

Файл: `console/nim/main.nim`. Читает `records.txt`:

```
ID: 101
Первая строка
Вторая строка
ID: 205
Другая запись
```

Сборка (нимкэш кладём в проект, чтобы не писать в `%USERPROFILE%`):

```
cd console\nim
nim c -d:release --nimcache:nimcache --out:records.exe main.nim
```

Запуск (идентификатор можно передать аргументом или ввести в stdin):

```
records.exe 205
records.exe < id.txt
```

Содержимое найденной записи печатается и сохраняется в `result.txt`.
Если идентификатор не найден или файл некорректен, выводится ошибка в stderr
и код возврата 1.

## Примечания

* В PowerShell оператор `<` не работает. Используйте
  `Get-Content input.txt | program` или `cmd /c "program < input.txt"`.
* Если в `cmd.exe` вместо русского текста «кракозябры», выполните
  `chcp 65001` перед запуском.
* Для Nim при переносе на другую машину нужен `libpthread.a` в `LIBRARY_PATH`
  (или MinGW с pthread); в текущей установке это уже настроено.
