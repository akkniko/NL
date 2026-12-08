//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 4.3 — Rust. TCP-сервер поиска максимального числа.
//
//  Клиент присылает строку с целыми числами через пробел, сервер находит
//  максимум и отвечает "MAX <число>". При пустой строке или некорректных
//  значениях возвращается "ERROR: ...". Используется только std::net/std::io.
//
//  Сборка и запуск сервера:
//    rustc -O server.rs -o server.exe
//    server.exe
//    server.exe 9092

use std::env;
use std::io::{BufRead, BufReader, Write};
use std::net::{TcpListener, TcpStream};

const DEFAULT_PORT: u16 = 9092;

fn parse_numbers(input: &str) -> Result<Vec<i64>, String> {
    let mut numbers = Vec::new();

    for token in input.split_whitespace() {
        match token.parse::<i64>() {
            Ok(value) => numbers.push(value),
            Err(_) => return Err(format!("invalid number: {}", token)),
        }
    }

    if numbers.is_empty() {
        return Err("empty sequence".to_string());
    }

    Ok(numbers)
}

fn handle_client(stream: TcpStream) {
    let reader_stream = match stream.try_clone() {
        Ok(clone) => clone,
        Err(_) => return,
    };

    let mut reader = BufReader::new(reader_stream);
    let mut line = String::new();

    if reader.read_line(&mut line).is_err() {
        return;
    }

    let response = match parse_numbers(&line) {
        Ok(numbers) => {
            let maximum = numbers.iter().max().expect("sequence is not empty");
            format!("MAX {}\n", maximum)
        }
        Err(message) => format!("ERROR: {}\n", message),
    };

    let mut writer = stream;
    let _ = writer.write_all(response.as_bytes());
}

fn main() {
    let port = env::args()
        .nth(1)
        .and_then(|value| value.parse::<u16>().ok())
        .unwrap_or(DEFAULT_PORT);

    let listener = TcpListener::bind(("127.0.0.1", port)).expect("failed to bind port");
    println!("Rust server listening on 127.0.0.1:{}", port);

    for stream in listener.incoming() {
        match stream {
            Ok(stream) => {
                std::thread::spawn(move || handle_client(stream));
            }
            Err(error) => eprintln!("connection error: {}", error),
        }
    }
}
