/*
 * Индивидуальная работа: 20 программ на 20 языках программирования.
 * Раздел 1.2 — D. Параллельный поиск одинаковых квадратных блоков матрицы.
 *
 * Пользователь задаёт матрицу N x N и размер блока K. Нужно найти все
 * квадратные блоки K x K, полностью совпадающие по значениям, и вывести
 * координаты (строка, столбец) их левых верхних углов.
 *
 * Поиск распределён между несколькими задачами пула std.parallelism:
 * каждая задача обрабатывает свою часть возможных начальных строк блоков.
 * Локальные списки блоков объединяются, сортируются по содержимому блока
 * (ключ строится из значений элементов) и группируются. Группы, в которых
 * больше одного блока, выводятся на печать.
 *
 * Формат ввода (stdin):
 *   N                    — размер матрицы
 *   N*N чисел            — элементы матрицы по строкам
 *   K                    — размер квадратного блока
 *
 * Сборка:  dmd -O main.d            (получится main.exe)
 * Запуск:  Get-Content input.txt | .\main.exe     (PowerShell)
 *          cmd /c "main.exe < input.txt"          (через cmd)
 */

import std.stdio;
import std.array : split;
import std.conv : to, ConvException;
import std.range : iota;
import std.parallelism : parallel;
import std.algorithm : sort, cmp;
import core.stdc.stdlib : exit;

/// Блок матрицы, представленный координатами левого верхнего угла
/// и строковым ключом содержимого.
struct Block {
    size_t row;
    size_t col;
    string key;
}

void fail(string message) {
    stderr.writeln("Ошибка: ", message);
    exit(1);
}

/// Считывает все целые числа со стандартного ввода.
int[] read_all_ints() {
    int[] values;

    foreach (line; stdin.byLine()) {
        foreach (token; line.split()) {
            try {
                values ~= to!int(token);
            } catch (ConvException) {
                fail("ожидалось целое число, получено \"" ~ token.idup ~ "\"");
            }
        }
    }

    return values;
}

/// Строит строковый ключ содержимого блока с разделителями,
/// чтобы разные блоки не могли дать одинаковый ключ.
string block_key(int[][] matrix, size_t row, size_t col, size_t block_size) {
    string key;

    foreach (dr; 0 .. block_size) {
        foreach (dc; 0 .. block_size) {
            key ~= to!string(matrix[row + dr][col + dc]);
            key ~= ",";
        }
        key ~= ";";
    }

    return key;
}

/// Обрабатывает все блоки, начинающиеся в строке row.
Block[] scan_row(int[][] matrix, size_t row, size_t cols, size_t block_size) {
    auto blocks = new Block[cols];

    foreach (col; 0 .. cols) {
        blocks[col] = Block(row, col, block_key(matrix, row, col, block_size));
    }

    return blocks;
}

void main() {
    auto data = read_all_ints();

    if (data.length < 2) {
        fail("нужно ввести N, матрицу N x N и размер блока K");
    }

    if (data[0] <= 0) {
        fail("размер матрицы N должен быть положительным");
    }

    auto n = cast(size_t) data[0];

    if (data.length < n * n + 2) {
        fail("недостаточно данных: ожидалось N*N элементов матрицы и K");
    }

    auto matrix = new int[][](n, n);
    size_t pos = 1;

    foreach (row; 0 .. n) {
        foreach (col; 0 .. n) {
            matrix[row][col] = data[pos];
            ++pos;
        }
    }

    auto k = data[pos];

    if (k <= 0) {
        fail("размер блока K должен быть положительным");
    }
    if (cast(size_t) k > n) {
        fail("размер блока K не может превышать N");
    }

    auto block_size = cast(size_t) k;
    auto cols = n - block_size + 1;

    // Параллельный проход: каждая итерация — отдельная начальная строка.
    auto partials = new Block[][](cols);
    foreach (row; parallel(iota(cols))) {
        partials[row] = scan_row(matrix, row, cols, block_size);
    }

    Block[] blocks;
    foreach (part; partials) {
        blocks ~= part;
    }

    // Сортировка по ключу делает одинаковые блоки соседними.
    blocks.sort!((a, b) => cmp(a.key, b.key) < 0);

    size_t index = 0;
    int groups = 0;

    while (index < blocks.length) {
        size_t next = index + 1;

        while (next < blocks.length && blocks[next].key == blocks[index].key) {
            ++next;
        }

        auto count = next - index;

        if (count > 1) {
            ++groups;
            writef("Группа %d: блок %dx%d встречается %d раз(а):",
                   groups, block_size, block_size, count);

            foreach (block; blocks[index .. next]) {
                writef(" (%d, %d)", block.row, block.col);
            }

            writeln();
        }

        index = next;
    }

    if (groups == 0) {
        writeln("Одинаковых квадратных блоков не найдено.");
    }
}

