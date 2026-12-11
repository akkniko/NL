# converting-data — инструкция

Раздел «Конвертация данных из одного формата в другой»: F#, Julia,
Clojure и Swift.

## Установленные инструменты

| Язык | Версия | Каталог (добавлен в `PATH`) |
|---|---|---|
| F# (.NET SDK) | 10.0.404 | `C:\Users\aptem\AppData\Local\lab-toolchains\dotnet-10.0.404` |
| Julia | 1.13.4 | `...\lab-toolchains\julia-1.13.4\bin` |
| Clojure | 1.12.8 | `...\lab-toolchains\clojure-1.12.8` (bat-обёртка) |
| Swift | — | не установлен (см. ниже) |

`...` — это `C:\Users\aptem\AppData\Local\lab-toolchains`.

**Перезапустите терминал** после установки. Проверка:

```
dotnet --version
julia -v
clojure -e "(println :ok)"
```

## 5.1. F# — конфигурация в JSON

Файл: `converting-data/f#/Program.fs`.

Читает `config.txt` со строками `key=value`; пустые строки и `#`-комментарии
пропускаются. Проверяются ключи и дубликаты, значения экранируются по
правилам JSON, результат пишется в `output.json` (UTF-8).

```
cd converting-data\f#
powershell -ExecutionPolicy Bypass -File run.ps1
```

`run.ps1` задаёт локальные `DOTNET_CLI_HOME` и `NUGET_PACKAGES`
(`converting-data\f#\.dotnet-home` и `.nuget-packages`), поэтому `dotnet`
не пытается создавать `C:\Users\<user>\.dotnet`. Если профиль доступен для
записи, можно запускать и напрямую: `dotnet build -c Release`, затем
`dotnet run -c Release` (именно в папке проекта, без пути к `Program.fs`).

Если `dotnet restore` предупреждает `NU1900` из-за недоступного nuget.org —
это не ошибка: FSharp.Core берётся из комплекта SDK, сборка проходит.

Пример `config.txt`:

```
# настройки
host=localhost
port=8080
title=Demo "quoted" value
```

Результат `output.json`:

```
{
  "host": "localhost",
  "port": "8080",
  "title": "Demo \"quoted\" value"
}
```

Повторный ключ и недопустимый ключ (с пробелом) дают ошибку и код 1.

## 5.2. Julia — ссылки из HTML в Markdown

Файл: `converting-data/julia/main.jl`.

Читает `input.html`, находит `<a href="...">текст</a>` (кавычки одинарные
или двойные), удаляет вложенные теги и пишет `links.md`.

```
cd converting-data\julia
julia main.jl
```

Пример `input.html`:

```
<a href="https://example.com">Example</a>
<A HREF='https://single.example/path'>Single <b>bold</b></A>
```

`links.md`:

```
[Example](https://example.com)
[Single bold](https://single.example/path)
```

## 5.3. Clojure — EDN в JSON

Файл: `converting-data/clojure/main.clj`.

Читает `input.edn` стандартным EDN-парсером и формирует JSON вручную:
строки, числа, `true/false`, `nil`, keywords, векторы, списки и карты.
Результат — `output.json` (UTF-8).

```
cd converting-data\clojure
clojure main.clj
```

`clojure.bat` — обёртка над `java -cp "...\*" clojure.main`, JDK уже в PATH.

Пример `input.edn`:

```
{:name "Alice"
 :age 30
 :active true
 :tags ["a" "b"]
 :address {:city "Moscow" :zip nil}}
```

Результат:

```
{"name":"Alice","age":30,"active":true,"tags":["a","b"],"address":{"city":"Moscow","zip":null}}
```

NaN/бесконечность, отношения (`1/2`) и нестроковые ключи карт недопустимы —
выводится ошибка и код 1.

## 5.4. Swift — TSV в GeoJSON

Файл: `converting-data/swift/main.swift`.

Читает `input.tsv` с обязательными столбцами `longitude` и `latitude`,
проверяет координаты и формирует `output.geojson` (FeatureCollection,
геометрия Point, остальные столбцы — в properties).

Сборка (когда установлен Swift):

```
cd converting-data\swift
swiftc main.swift -o geojson.exe
geojson.exe
```

**Swift не установлен.** Официальный Windows-тулчейн Swift 6.4 требует
Visual Studio 2022 с нагрузкой «C++ Build Tools» и Windows SDK, а установщик
весит ~2 ГБ и требует прав администратора. На машине есть только Visual
Studio 2017 (MSVC 14.16) без C++ workload, поэтому собрать и запустить
Swift-программу здесь не удалось. Код готов; после установки VS 2022 +
Swift из [swift.org/install/windows](https://www.swift.org/install/windows/)
достаточно команд выше.

Пример `input.tsv`:

```
longitude	latitude	name
37.6173	55.7558	Moscow
30.3351	59.9343	Saint Petersburg
```

## Примечания

* В PowerShell оператор `<` не работает; этим программам перенаправление
  не нужно — они читают файлы из текущего каталога.
* Если в `cmd.exe` кириллица выглядит «кракозябрами», выполните
  `chcp 65001`.
