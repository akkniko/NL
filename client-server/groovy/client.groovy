//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 4.2 — Groovy. TCP-клиент подсчёта символов Unicode.
//
//  Клиент отправляет серверу строку (по умолчанию — приветствие с эмодзи,
//  чтобы проверить суррогатные пары) и печатает ответ "LENGTH N".
//
//  Запуск:
//    groovy client.groovy
//    groovy client.groovy "Hello, world!"

import java.net.Socket
import java.nio.charset.StandardCharsets

//  Строка задана через \u-экранирование, чтобы исходник оставался ASCII
//  и не зависел от кодировки, в которой Groovy читает скрипт.
String defaultMessage = '\u041F\u0440\u0438\u0432\u0435\u0442, \u043C\u0438\u0440! \uD83C\uDF0D'
String message = args.length > 0 ? args.join(' ') : defaultMessage
int port = 9091

Socket socket = new Socket('127.0.0.1', port)
socket.withCloseable {
    def writer = new PrintWriter(new OutputStreamWriter(socket.outputStream, StandardCharsets.UTF_8), true)
    writer.println(message)

    def reader = new BufferedReader(new InputStreamReader(socket.inputStream, StandardCharsets.UTF_8))
    def response = reader.readLine()
    println "Answer: ${response}"
}
