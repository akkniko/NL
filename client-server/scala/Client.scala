//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 4.4 — Scala. TCP-клиент подбора ячейки склада.
//
//  Отправляет серверу команду "FIND length width height" и печатает ответ:
//  идентификатор ячейки или NONE.
//
//  Запуск:
//    scala Client
//    scala Client FIND 5 5 5
//    scala Client 9093 FIND 10 10 10

import java.io.{BufferedReader, InputStreamReader, OutputStreamWriter, PrintWriter}
import java.net.Socket
import java.nio.charset.StandardCharsets

object Client {
  def main(args: Array[String]): Unit = {
    val firstIsPort = args.headOption.exists(value => value.nonEmpty && value.forall(_.isDigit))
    val port = if (firstIsPort) args(0).toInt else 9093
    val commandParts = if (firstIsPort) args.drop(1) else args
    val command =
      if (commandParts.nonEmpty) commandParts.mkString(" ") else "FIND 5 5 5"

    val socket = new Socket("127.0.0.1", port)
    try {
      val writer = new PrintWriter(
        new OutputStreamWriter(socket.getOutputStream, StandardCharsets.UTF_8),
        true
      )
      val reader = new BufferedReader(
        new InputStreamReader(socket.getInputStream, StandardCharsets.UTF_8)
      )

      writer.println(command)
      println(s"Server response: ${reader.readLine()}")
    } finally {
      socket.close()
    }
  }
}
