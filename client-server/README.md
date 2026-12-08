# client-server — инструкция

Раздел «Клиент-серверное взаимодействие»: четыре TCP-приложения.
В каждом — сервер и клиент; сервер запускается в отдельном терминале и
работает до `Ctrl+C`.

## Установленные инструменты

| Язык | Версия | Каталог |
|---|---|---|
| Erlang/OTP | 27.3.4.20 | `...\lab-toolchains\erlang\bin` |
| Groovy | 5.1.4 (JDK 25) | `...\lab-toolchains\groovy-5.1.4\bin` |
| Rust | 1.100.1 (windows-gnu) | `...\lab-toolchains\rust-1.100.1\bin` |
| Scala | 3.10.1 | `...\lab-toolchains\scala3-3.10.1\bin` |

`...` — это `C:\Users\aptem\AppData\Local\lab-toolchains`. Все каталоги
добавлены в `PATH` пользователя; после установки перезапустите терминал.

Проверка:

```
erl -version
groovy --version
rustc --version
scalac -version
```

## 4.1. Erlang — PING/PONG

Файлы: `erlang/server.erl`, `erlang/client.erl`. Порт 9090.

```
cd client-server\erlang
erlc server.erl client.erl

# терминал 1 — сервер
erl -noshell -run server start

# терминал 2 — клиенты
erl -noshell -run client main PING -s init stop
erl -noshell -run client main HELLO -s init stop
```

Ожидаемый вывод: `PONG` и `ERROR: expected PING`.

## 4.2. Groovy — длина строки в Unicode

Файлы: `groovy/server.groovy`, `groovy/client.groovy`. Порт 9091.

```
cd client-server\groovy

# терминал 1
groovy server.groovy

# терминал 2
groovy client.groovy
groovy client.groovy "Hello"
```

Клиент по умолчанию отправляет строку с эмодзи
(`Привет, мир! 🌍`), сервер отвечает `LENGTH 14` (эмодзи — один code point).
Для `Hello` — `LENGTH 5`.

## 4.3. Rust — максимум в последовательности

Файлы: `rust/server.rs`, `rust/client.rs`. Порт 9092.

Сборка (флаг `link-self-contained` использует библиотеки MinGW из комплекта
Rust; `gcc` для линковки уже есть в `PATH`):

```
cd client-server\rust
rustc -O -C link-self-contained=yes server.rs -o server.exe
rustc -O -C link-self-contained=yes client.rs -o client.exe
```

Запуск:

```
# терминал 1
server.exe

# терминал 2
client.exe
client.exe 5 1 8
client.exe abc
```

Ответы: `MAX 9` (по умолчанию), `MAX 8`, `ERROR: invalid number: abc`.

## 4.4. Scala — подбор ячейки склада

Файлы: `scala/Server.scala`, `scala/Client.scala`, данные —
`scala/warehouse.csv`. Порт 9093.

Сборка:

```
cd client-server\scala
scalac Server.scala Client.scala
```

Запуск сервера и клиента через `java -cp` (штатный launcher `scala`
в этом окружении пытается писать в заблокированный кэш Coursier):

```
# терминал 1
java -cp ".;C:\Users\aptem\AppData\Local\lab-toolchains\scala3-3.10.1\lib\*" Server

# терминал 2
java -cp ".;C:\Users\aptem\AppData\Local\lab-toolchains\scala3-3.10.1\lib\*" Client FIND 5 5 5
java -cp ".;C:\Users\aptem\AppData\Local\lab-toolchains\scala3-3.10.1\lib\*" Client FIND 4 4 19
```

Клиент также понимает первым аргументом порт:
`Client 9093 FIND 6 6 6`.

Логика: посылка помещается в ячейку, если после сортировки измерений каждое
измерение посылки не больше соответствующего измерения ячейки (это покрывает
все повороты). Из подходящих свободных ячеек выбирается минимальная по
объёму, при равенстве — с меньшим `id`. Ячейка помечается занятой.

Ожидаемая последовательность для тестового `warehouse.csv`:

| Запрос | Ответ | Почему |
|---|---|---|
| `FIND 5 5 5` | `A2` | объём 216 — минимум |
| `FIND 5 5 5` | `C1` | A2 занята, C1 (512) меньше A1 (1000) |
| `FIND 4 4 19` | `B1` | поворот: 19×4×4 влезает в 4×4×20 |
| `FIND 1 1 1` | `A1` | осталась только A1 |
| `FIND 1 1 1` | `NONE` | свободных нет |
| `PING` | `ERROR: expected FIND length width height` | неверный запрос |

## Примечания

* Серверы слушают `127.0.0.1`; порты 9090–9093 должны быть свободны.
* В PowerShell запуск `program < file` невозможен (символ `<` зарезервирован),
  но этим программам перенаправление не нужно — параметры передаются
  аргументами.
* Если после запуска сервера порт занят, найдите процесс:
  `netstat -ano | findstr :9093` и завершите его через `taskkill /PID <pid> /F`.
