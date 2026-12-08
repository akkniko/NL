#  Индивидуальная работа: 20 программ на 20 языках программирования.
#  Раздел 3.4 — Nim. Извлечение многострочной записи по идентификатору.
#
#  Файл records.txt содержит записи вида:
#    ID: <идентификатор>
#    строка содержимого
#    ...
#  Новая запись начинается со строки "ID: ...". Программа принимает
#  идентификатор, находит запись, выводит её содержимое в консоль и
#  сохраняет в result.txt. Обрабатываются отсутствующие и некорректные
#  записи.
#
#  Сборка и запуск:
#    nim c -d:release main.nim
#    main.exe < id.txt
#    main.exe <id>

import std/[os, strutils]

type
  Record = object
    id: string
    content: seq[string]

proc parseRecords(path: string): seq[Record] =
  var records: seq[Record]
  var currentId = ""
  var currentContent: seq[string] = @[]

  for line in lines(path):
    let trimmed = line.strip()

    if trimmed.startsWith("ID:"):
      if currentId.len > 0:
        records.add Record(id: currentId, content: currentContent)

      let rawId = if trimmed.len > 3: trimmed[3 .. ^1].strip() else: ""
      if rawId.len == 0:
        raise newException(ValueError, "empty record ID")

      currentId = rawId
      currentContent = @[]
    else:
      if currentId.len == 0:
        if trimmed.len > 0:
          raise newException(ValueError, "content before first ID")
      else:
        currentContent.add line

  if currentId.len > 0:
    records.add Record(id: currentId, content: currentContent)

  records

proc findRecord(records: seq[Record], id: string): int =
  for index, record in records:
    if record.id == id:
      return index
  -1

proc main() =
  let arguments = commandLineParams()
  var requested: string

  if arguments.len > 0:
    requested = arguments[0].strip()
  else:
    stdout.write("Enter record ID: ")
    stdout.flushFile()

    try:
      requested = stdin.readLine().strip()
    except EOFError:
      stderr.writeLine("ERROR: no ID provided")
      quit(1)

  if requested.len == 0:
    stderr.writeLine("ERROR: empty ID")
    quit(1)

  if not fileExists("records.txt"):
    stderr.writeLine("ERROR: records.txt not found")
    quit(1)

  var records: seq[Record]
  try:
    records = parseRecords("records.txt")
  except ValueError as error:
    stderr.writeLine("ERROR: " & error.msg)
    quit(1)

  let index = findRecord(records, requested)
  if index < 0:
    stderr.writeLine("ERROR: record not found: " & requested)
    quit(1)

  let text = records[index].content.join("\n")
  if text.len > 0:
    echo text

  writeFile("result.txt", if text.len > 0: text & "\n" else: "")
  quit(0)

main()
