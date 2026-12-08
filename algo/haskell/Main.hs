--  Индивидуальная работа: 20 программ на 20 языках программирования.
--  Раздел 2.1 — Haskell. Обход шахматной доски конём.
--
--  Программа получает размер доски N x N и начальную позицию коня
--  (нумерация строк и столбцов — с единицы) и ищет последовательность
--  ходов, при которой конь посещает каждую клетку ровно один раз.
--
--  Используется рекурсивный поиск с возвратом (backtracking).
--  Чтобы сократить перебор, на каждом шаге кандидаты упорядочиваются
--  по эвристике Варнсдорфа: сначала пробуются клетки, из которых
--  доступно меньше всего ещё не посещённых продолжений.
--
--  Формат ввода (stdin): три целых числа — N, строка, столбец.
--  Пример:  8 1 1
--
--  Сборка:  ghc -O2 Main.hs -o knight.exe
--  Запуск:  knight.exe < input.txt
--           (или: runghc Main.hs)

module Main (main) where

import Data.Foldable (asum)
import Data.List (sortOn)
import System.Exit (exitFailure)
import System.IO (hPutStrLn, stderr)
import Text.Read (readMaybe)

--  Клетка доски в нулевой нумерации: (строка, столбец).
type Square = (Int, Int)

--  Все восемь смещений хода коня.
knightDeltas :: [(Int, Int)]
knightDeltas =
  [ (1, 2), (2, 1), (2, -1), (1, -2)
  , (-1, -2), (-2, -1), (-2, 1), (-1, 2)
  ]

--  Клетки, куда конь может пойти с данной, не выходя за доску.
movesFrom :: Int -> Square -> [Square]
movesFrom n (row, col) =
  [ (row + dr, col + dc)
  | (dr, dc) <- knightDeltas
  , let nr = row + dr
  , let nc = col + dc
  , nr >= 0, nr < n, nc >= 0, nc < n
  ]

--  Эвристика Варнсдорфа: сколько ещё не посещённых клеток доступно
--  из данной. Чем меньше — тем раньше стоит пробовать эту клетку.
onwardDegree :: Int -> [Square] -> Square -> Int
onwardDegree n visited square =
  length [ next | next <- movesFrom n square, next `notElem` visited ]

--  Поиск обхода с возвратом.
knightTour :: Int -> Square -> Maybe [Square]
knightTour n start = go start [start] (n * n)
  where
    go :: Square -> [Square] -> Int -> Maybe [Square]
    go current path remaining
      | remaining <= 1 = Just (reverse path)
      | otherwise =
          let candidates = filter (`notElem` path) (movesFrom n current)
              ordered = sortOn (onwardDegree n path) candidates
          in asum [ go next (next : path) (remaining - 1) | next <- ordered ]

--  Разбор входа: ровно три целых числа.
parseInput :: String -> Either String (Int, Int, Int)
parseInput input =
  case (traverse readMaybe (words input) :: Maybe [Int]) of
    Just [n, r, c] -> Right (n, r, c)
    _ -> Left "ожидается три целых числа: N, строка, столбец (нумерация с 1)"

main :: IO ()
main = do
  input <- getContents

  case parseInput input of
    Left err -> failWith err
    Right (n, r, c)
      | n < 1 || n > 12 ->
          failWith "N должно быть от 1 до 12"
      | r < 1 || r > n || c < 1 || c > n ->
          failWith "начальная позиция вне доски"
      | otherwise ->
          case knightTour n (r - 1, c - 1) of
            Nothing -> do
              putStrLn "Обход не найден."
              exitFailure
            Just path -> do
              putStrLn
                ( "Обход доски " ++ show n ++ "x" ++ show n
                    ++ " из клетки (" ++ show r ++ ", " ++ show c ++ "):"
                )
              mapM_ printStep (zip [1 :: Int ..] path)
  where
    failWith :: String -> IO a
    failWith message = do
      hPutStrLn stderr ("Ошибка: " ++ message)
      exitFailure

    printStep :: (Int, Square) -> IO ()
    printStep (number, (row, col)) =
      putStrLn
        ( show number ++ ". (" ++ show (row + 1) ++ ", " ++ show (col + 1) ++ ")" )
