//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 4.3 — Rust. TCP-клиент поиска максимального числа.
//
//  Клиент отправляет серверу последовательность целых чисел (аргументы
//  командной строки; по умолчанию "3 7 2 9 4") и печатает ответ.
//
//  Сборка и запуск:
//    rustc -O client.rs -o client.exe
//    client.exe 3 7 2 9 4
//    client.exe

use std::env;
use std::io::{BufRead, BufReader, Write};
use std::net::TcpStream;

const DEFAULT_PORT: u16 = 9092;

fn main() {
    let arguments: Vec<String> = env::args().skip(1).collect();

    let payload = if arguments.is_empty() {
        "3 7 2 9 4".to_string()
    } else {
        arguments.join(" ")
    };

    let mut stream =
        TcpStream::connect(("127.0.0.1", DEFAULT_PORT)).expect("failed to connect to server");

    stream
        .write_all(format!("{}\n", payload).as_bytes())
        .expect("failed to send request");

    let mut reader = BufReader::new(stream);
    let mut response = String::new();
    reader
        .read_line(&mut response)
        .expect("failed to read response");

    println!("{}", response.trim_end());
}
