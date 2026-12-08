# Индивидуальная работа: 20 программ на 20 языках программирования.
# Раздел 1.3 — Elixir. Параллельное построение строк треугольника Паскаля.
#
# Для каждой строки создаётся отдельная задача (Task.async), которая
# вычисляет её коэффициенты через биномиальные коэффициенты. Главный
# процесс дожидается результатов (Task.await), упорядочивает их по номеру
# строки и печатает треугольник, начиная с нулевой строки.
#
# Запуск: elixir main.exs

defmodule Pascal do
  @moduledoc false

  @doc "Строка `n` треугольника Паскаля (нумерация с нуля)."
  def row(n) do
    0..n
    |> Enum.map(&binomial(n, &1))
  end

  # C(n, 0) = 1 и C(n, n) = 1 — крайние элементы строки.
  defp binomial(_n, 0), do: 1
  defp binomial(n, n), do: 1

  # C(n, k) = C(n, k-1) * (n - k + 1) / k — точное целочисленное деление
  # на каждом шаге, без вычисления факториалов целиком.
  defp binomial(n, k) do
    k = min(k, n - k)
    Enum.reduce(1..k, 1, fn i, acc -> div(acc * (n - i + 1), i) end)
  end
end

defmodule Main do
  @moduledoc false

  def run do
    case read_count() do
      {:ok, count} ->
        rows = build_rows(count)

        IO.puts("Треугольник Паскаля (#{count} строк):")

        rows
        |> Enum.with_index()
        |> Enum.each(fn {row, index} ->
          IO.puts("#{pad(index)}: #{Enum.join(row, " ")}")
        end)

      {:error, reason} ->
        IO.puts(:stderr, "Ошибка ввода: #{reason}")
        System.halt(1)
    end
  end

  # Ноль строк — пустой список (иначе 0..-1 дал бы диапазон [0, -1]).
  defp build_rows(0), do: []

  defp build_rows(count) do
    0..(count - 1)
    |> Enum.map(fn index -> Task.async(fn -> {index, Pascal.row(index)} end) end)
    |> Enum.map(&Task.await(&1, 60_000))
    |> Enum.sort_by(&elem(&1, 0))
    |> Enum.map(&elem(&1, 1))
  end

  defp pad(number) when number < 10, do: " #{number}"
  defp pad(number), do: Integer.to_string(number)

  defp read_count do
    case IO.gets("Введите количество строк: ") do
      :eof ->
        {:error, "входные данные отсутствуют"}

      line when is_binary(line) ->
        text = String.trim(line)

        if text == "" do
          {:error, "входные данные отсутствуют"}
        else
          case Integer.parse(text) do
            {value, ""} when value >= 0 -> {:ok, value}
            _ -> {:error, "ожидалось целое неотрицательное число"}
          end
        end
    end
  end
end

Main.run()
