(*  Индивидуальная работа: 20 программ на 20 языках программирования.
    Раздел 2.2 — OCaml. Определитель матрицы разложением по первой строке.

    Программа получает размер квадратной матрицы N и её элементы,
    вычисляет определитель рекурсивно по формуле Лапласа: для каждого
    элемента первой строки строится минор (матрица без первой строки и
    столбца этого элемента), а результат складывается с чередующимися
    знаками. Базовый случай — матрица 1x1.

    Формат ввода (stdin): N, затем N*N целых чисел.
    Пример:
      3
      2 1 3
      0 4 5
      1 0 6

    Сборка:  ocamlc -o determinant.exe main.ml
    Запуск:  determinant.exe < input.txt
             (или: ocaml main.ml < input.txt) *)

exception Bad_input of string

(*  Читает весь stdin и разбивает его на токены по пробельным символам. *)
let read_tokens () =
  let buffer = Buffer.create 1024 in
  (try
     while true do
       Buffer.add_string buffer (input_line stdin);
       Buffer.add_char buffer ' '
     done
   with End_of_file -> ());

  String.map (function '\t' | '\r' -> ' ' | c -> c) (Buffer.contents buffer)
  |> String.split_on_char ' '
  |> List.filter (fun token -> token <> "")

let parse_int token =
  try int_of_string token
  with Failure _ -> raise (Bad_input ("не целое число: " ^ token))

let rec take count list =
  if count <= 0 then []
  else
    match list with
    | [] -> []
    | value :: rest -> value :: take (count - 1) rest

let rec drop count list =
  if count <= 0 then list
  else
    match list with
    | [] -> []
    | _ :: rest -> drop (count - 1) rest

(*  Собирает список строк длины [size] из плоского списка значений. *)
let build_rows size values =
  let rec loop rows remaining =
    if rows = 0 then []
    else take size remaining :: loop (rows - 1) (drop size remaining)
  in
  loop size values

(*  Удаляет элемент с индексом [index] (нумерация с нуля). *)
let rec remove_at index list =
  match list with
  | [] -> []
  | _ :: rest when index = 0 -> rest
  | value :: rest -> value :: remove_at (index - 1) rest

(*  Определитель разложением по первой строке (формула Лапласа). *)
let rec determinant matrix =
  match matrix with
  | [] -> raise (Bad_input "пустая матрица")
  | [ row ] ->
      (match row with
       | [ value ] -> value
       | _ -> raise (Bad_input "матрица должна быть квадратной"))
  | first_row :: rest_rows ->
      let size = List.length first_row in

      List.iter
        (fun row ->
          if List.length row <> size then
            raise (Bad_input "матрица должна быть квадратной"))
        matrix;

      let minor column = List.map (fun row -> remove_at column row) rest_rows in

      let rec expand column acc = function
        | [] -> acc
        | value :: tail ->
            let sign = if column mod 2 = 0 then 1 else -1 in
            let acc = acc + (sign * value * determinant (minor column)) in
            expand (column + 1) acc tail
      in

      expand 0 0 first_row

let () =
  try
    let tokens = read_tokens () in
    let values = List.map parse_int tokens in

    match values with
    | [] -> raise (Bad_input "входные данные пусты")
    | size :: cells ->
        if size < 1 then
          raise (Bad_input "размер матрицы должен быть положительным");

        let needed = size * size in
        let actual = List.length cells in
        if actual < needed then
          raise
            (Bad_input
               (Printf.sprintf "ожидалось %d элементов матрицы, получено %d" needed actual));
        if actual > needed then
          raise (Bad_input "лишние данные после элементов матрицы");

        let matrix = build_rows size cells in
        let result = determinant matrix in
        Printf.printf "Определитель матрицы %dx%d: %d\n" size size result
  with
  | Bad_input message ->
      Printf.eprintf "Ошибка: %s\n" message;
      exit 1
  | Failure message ->
      Printf.eprintf "Ошибка: %s\n" message;
      exit 1
