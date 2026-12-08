//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 4.2 — Groovy. TCP-сервер подсчёта символов Unicode.
//
//  Сервер принимает одну строку и возвращает "LENGTH N", где N — число
//  Unicode code points (а не байтов UTF-8 и не единиц UTF-16).
//  Используются стандартные сокеты Java и String.codePointCount.
//
//  Запуск сервера:
//    groovy server.groovy
//    groovy server.groovy 9091

import java.net.ServerSocket
import java.nio.charset.StandardCharsets
import java.util.concurrent.Executors

int port = args.length > 0 ? args[0] as int : 9091
def pool = Executors.newCachedThreadPool()
def server = new ServerSocket(port)
println "Groovy server listening on 127.0.0.1:${port}"

while (true) {
    def socket = server.accept()
    pool.submit({
        socket.withCloseable {
            def reader = new BufferedReader(new InputStreamReader(socket.inputStream, StandardCharsets.UTF_8))
            def writer = new PrintWriter(new OutputStreamWriter(socket.outputStream, StandardCharsets.UTF_8), true)
            def line = reader.readLine()
            if (line != null) {
                int count = line.codePointCount(0, line.length())
                writer.println("LENGTH ${count}")
            }
        }
    } as Runnable)
}
