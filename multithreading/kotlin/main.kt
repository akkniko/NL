/*
 * Индивидуальная работа: 20 программ на 20 языках программирования.
 * Раздел 1.4 — Kotlin.
 *
 * Задача: параллельный расчёт длины нескольких маршрутов.
 * Каждый маршрут — последовательность двумерных точек (X, Y). Длина маршрута
 * равна сумме евклидовых расстояний между соседними точками.
 *
 * Для каждого маршрута в пуле потоков создаётся отдельная задача:
 * ExecutorService + Callable<Double> + Future<Double>. Главный поток
 * дожидается завершения всех задач, собирает результаты и выводит длины.
 *
 * Формат входных данных (stdin):
 *   N                       — количество маршрутов (целое число > 0)
 *   для каждого маршрута:
 *     <имя> <M>             — имя маршрута (без пробелов) и число точек (M >= 2)
 *     x1 y1                 — координаты точки (по одной паре на строку)
 *     ...
 *     xM yM
 *
 * Пример:
 *   3
 *   Северный 4
 *   0 0
 *   3 4
 *   3 8
 *   0 8
 *   Южный 3
 *   0 0
 *   0 5
 *   12 5
 *   Кольцевой 2
 *   -2.5 1.5
 *   2.5 -1.5
 *
 * Сборка и запуск:
 *   kotlinc main.kt -include-runtime -d route-lengths.jar
 *   java -jar route-lengths.jar < input.txt
 */

import java.util.Locale
import java.util.concurrent.Callable
import java.util.concurrent.ExecutionException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.Future
import java.util.concurrent.TimeUnit
import kotlin.math.hypot
import kotlin.system.exitProcess

/** Точка на плоскости. */
private data class Point(val x: Double, val y: Double)

/** Маршрут — именованная последовательность точек. */
private class Route(val name: String, val points: List<Point>) {

    /** Длина маршрута: сумма евклидовых расстояний между соседними точками. */
    fun length(): Double {
        var total = 0.0
        for (i in 1 until points.size) {
            val previous = points[i - 1]
            val current = points[i]
            total += hypot(current.x - previous.x, current.y - previous.y)
        }
        return total
    }
}

/**
 * Задача для пула потоков: вычисляет длину одного маршрута.
 * Результат возвращается главному потоку через [Future].
 */
private class RouteLengthTask(private val route: Route) : Callable<Double> {
    override fun call(): Double = route.length()
}

/** Ошибка во входных данных. */
private class InputException(message: String) : Exception(message)

/** Ошибка при параллельном вычислении. */
private class ComputeException(message: String, cause: Throwable? = null) : Exception(message, cause)

/**
 * Последовательное чтение элементов входных данных с проверкой типов.
 */
private class TokenReader(private val tokens: List<String>) {
    private var position = 0

    fun hasMore(): Boolean = position < tokens.size

    fun word(what: String): String {
        if (position >= tokens.size) {
            throw InputException("не хватает данных: ожидалось $what")
        }
        return tokens[position++]
    }

    fun int(what: String): Int {
        val raw = word(what)
        return raw.toIntOrNull()
            ?: throw InputException("$what: ожидалось целое число, получено \"$raw\"")
    }

    fun double(what: String): Double {
        val raw = word(what)
        val value = raw.toDoubleOrNull()
            ?: throw InputException("$what: ожидалось число, получено \"$raw\"")
        if (value.isNaN() || value.isInfinite()) {
            throw InputException("$what: недопустимое значение \"$raw\"")
        }
        return value
    }
}

private val WHITESPACE = Regex("\\s+")

private val USAGE = """
    Формат входных данных:
      N                      — количество маршрутов (целое число > 0)
      для каждого маршрута:
        <имя> <M>            — имя маршрута (без пробелов) и число точек (M >= 2)
        x1 y1                — координаты точки (по одной паре на строку)
        ...
        xM yM
""".trimIndent()

/** Считывает описание маршрутов из стандартного потока ввода. */
private fun readRoutes(): List<Route> {
    val text = generateSequence { readlnOrNull() }.joinToString("\n")
    if (text.isBlank()) {
        throw InputException("входные данные пусты")
    }

    val tokens = text.split(WHITESPACE).filter { it.isNotEmpty() }
    val reader = TokenReader(tokens)

    val routeCount = reader.int("количество маршрутов")
    if (routeCount <= 0) {
        throw InputException("количество маршрутов должно быть положительным, получено $routeCount")
    }

    val routes = ArrayList<Route>(routeCount)
    repeat(routeCount) { index ->
        val routeNumber = index + 1
        val name = reader.word("имя маршрута №$routeNumber")
        val pointCount = reader.int("число точек маршрута \"$name\"")
        if (pointCount < 2) {
            throw InputException("маршрут \"$name\": нужно не менее двух точек, получено $pointCount")
        }

        val points = ArrayList<Point>(pointCount)
        repeat(pointCount) { pointIndex ->
            val x = reader.double("координата X точки №${pointIndex + 1} маршрута \"$name\"")
            val y = reader.double("координата Y точки №${pointIndex + 1} маршрута \"$name\"")
            points.add(Point(x, y))
        }
        routes.add(Route(name, points))
    }

    if (reader.hasMore()) {
        throw InputException("лишние данные после описания маршрутов")
    }
    return routes
}

/**
 * Запускает по одной задаче [RouteLengthTask] на каждый маршрут
 * в пуле потоков и собирает результаты через [Future.get].
 */
private fun computeLengths(routes: List<Route>): List<Double> {
    val poolSize = minOf(routes.size, Runtime.getRuntime().availableProcessors().coerceAtLeast(1))
    val executor: ExecutorService = Executors.newFixedThreadPool(poolSize)
    try {
        val futures: List<Future<Double>> = routes.map { route ->
            executor.submit(RouteLengthTask(route))
        }
        return futures.map { future ->
            try {
                future.get()
            } catch (e: ExecutionException) {
                throw ComputeException(
                    "не удалось вычислить длину маршрута: ${e.cause?.message ?: e.message}",
                    e.cause
                )
            }
        }
    } catch (e: InterruptedException) {
        Thread.currentThread().interrupt()
        throw ComputeException("вычисление было прервано", e)
    } finally {
        executor.shutdown()
        try {
            if (!executor.awaitTermination(5, TimeUnit.SECONDS)) {
                executor.shutdownNow()
            }
        } catch (e: InterruptedException) {
            executor.shutdownNow()
            Thread.currentThread().interrupt()
        }
    }
}

/** Выводит длины маршрутов в порядке их описания. */
private fun printLengths(routes: List<Route>, lengths: List<Double>) {
    println("Длины маршрутов (сумма евклидовых расстояний между точками):")
    routes.forEachIndexed { index, route ->
        println(String.format(Locale.US, "  %-20s %12.3f", route.name, lengths[index]))
    }
}

fun main() {
    val routes = try {
        readRoutes()
    } catch (e: InputException) {
        System.err.println("Ошибка ввода: ${e.message}")
        System.err.println()
        System.err.println(USAGE)
        exitProcess(1)
    }

    val lengths = try {
        computeLengths(routes)
    } catch (e: ComputeException) {
        System.err.println("Ошибка вычисления: ${e.message}")
        exitProcess(1)
    }

    printLengths(routes, lengths)
}
