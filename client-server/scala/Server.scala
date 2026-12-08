//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 4.4 — Scala. TCP-сервис подбора свободной ячейки склада.
//
//  При запуске сервер читает warehouse.csv: id, длина, ширина, высота,
//  доступность (true/false). Клиент присылает "FIND length width height".
//  Сервер проверяет свободные ячейки, допускает поворот посылки (любую
//  перестановку измерений), выбирает ячейку с наименьшим объёмом
//  (при равенстве — с меньшим id), помечает её занятой и отвечает id
//  либо NONE.
//
//  Сборка и запуск:
//    scalac Server.scala Client.scala
//    scala Server
//    scala Server 9093 warehouse.csv

import java.io.{BufferedReader, InputStreamReader, OutputStreamWriter, PrintWriter}
import java.net.{ServerSocket, Socket}
import java.nio.charset.StandardCharsets
import scala.io.Source

final case class Cell(id: String, length: Int, width: Int, height: Int, var free: Boolean) {
  def volume: Long = length.toLong * width.toLong * height.toLong
}

object Server {
  private val Lock = new Object

  def main(args: Array[String]): Unit = {
    val port = if (args.nonEmpty) args(0).toInt else 9093
    val csvPath = if (args.length > 1) args(1) else "warehouse.csv"

    val cells = loadCells(csvPath)
    println(s"Scala server listening on 127.0.0.1:$port")
    println(s"Loaded ${cells.size} cells from $csvPath")

    val server = new ServerSocket(port)
    while (true) {
      val socket = server.accept()
      val worker = new Thread(new Runnable {
        override def run(): Unit = handle(socket, cells)
      })
      worker.start()
    }
  }

  private def loadCells(path: String): Vector[Cell] = {
    val source = Source.fromFile(path, "UTF-8")
    try {
      source
        .getLines()
        .map(_.trim)
        .filter(line => line.nonEmpty && !line.startsWith("#"))
        .map { line =>
          val parts = line.split(",").map(_.trim)
          require(parts.length >= 5, s"bad CSV line: $line")
          Cell(
            id = parts(0),
            length = parts(1).toInt,
            width = parts(2).toInt,
            height = parts(3).toInt,
            free = parts(4).equalsIgnoreCase("true")
          )
        }
        .toVector
    } finally {
      source.close()
    }
  }

  // Посылка помещается в ячейку, если после сортировки измерений каждое
  // измерение посылки не больше соответствующего измерения ячейки.
  // Сортировка покрывает все допустимые повороты.
  private def fits(packageDims: Seq[Int], cellDims: Seq[Int]): Boolean = {
    val sortedPackage = packageDims.sorted
    val sortedCell = cellDims.sorted
    sortedPackage.zip(sortedCell).forall { case (need, have) => need <= have }
  }

  private def handle(socket: Socket, cells: Vector[Cell]): Unit = {
    try {
      val reader = new BufferedReader(
        new InputStreamReader(socket.getInputStream, StandardCharsets.UTF_8)
      )
      val writer = new PrintWriter(
        new OutputStreamWriter(socket.getOutputStream, StandardCharsets.UTF_8),
        true
      )

      val line = reader.readLine()
      if (line != null) {
        writer.println(process(line, cells))
      }
    } finally {
      socket.close()
    }
  }

  private def process(line: String, cells: Vector[Cell]): String = {
    val parts = line.trim.split("\\s+")

    if (parts.length != 4 || !parts(0).equalsIgnoreCase("FIND")) {
      return "ERROR: expected FIND length width height"
    }

    val dimensions = parts.drop(1).map(_.toIntOption)
    if (dimensions.exists(_.isEmpty)) {
      return "ERROR: dimensions must be integers"
    }

    val packageDims = dimensions.flatten
    if (packageDims.exists(_ <= 0)) {
      return "ERROR: dimensions must be positive"
    }

    Lock.synchronized {
      val suitable = cells.filter { cell =>
        cell.free && fits(packageDims, Seq(cell.length, cell.width, cell.height))
      }

      if (suitable.isEmpty) {
        "NONE"
      } else {
        val best = suitable.minBy(cell => (cell.volume, cell.id))
        best.free = false
        best.id
      }
    }
  }
}
