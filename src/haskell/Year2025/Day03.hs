import Data.Array
import Data.Char

-- | First solution - works for part 1
maxLowJoltage :: String -> Int
maxLowJoltage battery = head candidates
  where
    candidates =
      [ tens * 10 + units
        | x <- reverse ['0' .. '9'],
          let (pre, post) = break (== x) battery,
          not (null post), -- X exists in the string
          let remaining = tail post,
          not (null remaining), -- There is stuff after x
          let units = maximum (map digitToInt remaining),
          let tens = digitToInt x
      ]

findMaxKeepRest :: (Ord a) => Int -> [a] -> (a, [a])
findMaxKeepRest y xs = (maxVal, tail matchAndRest)
  where
    searchLen = length xs - y
    maxVal = maximum (take searchLen xs)
    (_, matchAndRest) = break (== maxVal) xs

maxHighJoltage :: Int -> String -> Int
maxHighJoltage digits battery = mhj' (map digitToInt battery) digits 0
  where
    mhj' left 0 acc = acc
    mhj' left rem acc = mhj' rest keep (digit * (10 ^ keep) + acc)
      where
        (digit, rest) = findMaxKeepRest keep left
        keep = rem - 1

solveWith :: (a -> Int) -> [a] -> Int
solveWith = fmap sum . map

part1 = solveWith (maxHighJoltage 2)

part2 = solveWith (maxHighJoltage 12)

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/03/test"
  puzzle <- readFile "../../../inputs/2025/03/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  putStrLn $ "Test part1: " <> show (part1 testPuzzle) -- 357
  putStrLn $ "Actual part1: " <> show (part1 actualPuzzle) -- 17359
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 3121910778619
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 172787336861064
  where
    parse = lines
