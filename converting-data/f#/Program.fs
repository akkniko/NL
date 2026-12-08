//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 5.1 — F#. Преобразование конфигурационного файла в JSON.
//
//  Входной файл config.txt содержит строки key=value. Пустые строки и
//  строки, начинающиеся с '#', игнорируются. Ключи проверяются, повторные
//  ключи запрещены, значения экранируются по правилам JSON. Результат
//  записывается в output.json (UTF-8).
//
//  Сборка и запуск:
//    dotnet build -c Release
//    dotnet run -c Release
//  или напрямую:
//    dotnet fsi Program.fs

open System
open System.Collections.Generic
open System.IO
open System.Text

exception ConfigError of string

type Entry = { Key: string; Value: string }

let isValidKey (key: string) =
    key.Length > 0
    && key |> Seq.forall (fun c -> Char.IsLetterOrDigit c || c = '_' || c = '-' || c = '.')

let escapeJson (value: string) =
    let builder = StringBuilder()

    for character in value do
        match character with
        | '"' -> builder.Append("\\\"") |> ignore
        | '\\' -> builder.Append("\\\\") |> ignore
        | '\n' -> builder.Append("\\n") |> ignore
        | '\r' -> builder.Append("\\r") |> ignore
        | '\t' -> builder.Append("\\t") |> ignore
        | c when c < ' ' -> builder.AppendFormat("\\u{0:x4}", int c) |> ignore
        | c -> builder.Append(c) |> ignore

    builder.ToString()

let parseConfig (lines: string[]) =
    let entries = ResizeArray<Entry>()
    let seen = HashSet<string>()

    lines
    |> Array.iteri (fun index line ->
        let trimmed = line.Trim()

        if trimmed.Length > 0 && not (trimmed.StartsWith("#")) then
            let separator = trimmed.IndexOf('=')

            if separator < 0 then
                raise (ConfigError(sprintf "line %d: expected key=value" (index + 1)))

            let key = trimmed.Substring(0, separator).Trim()
            let value = trimmed.Substring(separator + 1).Trim()

            if not (isValidKey key) then
                raise (ConfigError(sprintf "line %d: invalid key '%s'" (index + 1) key))

            if not (seen.Add key) then
                raise (ConfigError(sprintf "line %d: duplicate key '%s'" (index + 1) key))

            entries.Add { Key = key; Value = value })

    entries |> Seq.toList

let buildJson (entries: Entry list) =
    match entries with
    | [] -> "{}"
    | _ ->
        let rows =
            entries
            |> List.map (fun entry ->
                sprintf "  \"%s\": \"%s\"" (escapeJson entry.Key) (escapeJson entry.Value))

        "{\n" + String.Join(",\n", rows) + "\n}"

[<EntryPoint>]
let main _ =
    try
        let lines = File.ReadAllLines("config.txt", Encoding.UTF8)
        let entries = parseConfig lines
        let json = buildJson entries

        File.WriteAllText("output.json", json, UTF8Encoding(false))
        printfn "Wrote %d key(s) to output.json" entries.Length
        0
    with
    | ConfigError message ->
        Console.Error.WriteLine("ERROR: " + message)
        1
    | :? IOException as error ->
        Console.Error.WriteLine("ERROR: " + error.Message)
        1
