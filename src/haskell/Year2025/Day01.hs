import Data.List (mapAccumL)

toRotation :: String -> Int
toRotation (d : num) = read num * direction
  where
    direction = case d of
      'L' -> -1
      'R' -> 1
      _ -> undefined

radialAdd :: Int -> Int -> Int
radialAdd a b = (a + b) `mod` 100

steps = scanl radialAdd 50

countZeroes = length . filter (== 0)

part1 = countZeroes . steps

part2 :: [Int] -> Int
part2 rotations = sum counts
  where
    (_, counts) = mapAccumL countZeroesForStep 50 rotations

    countZeroesForStep :: Int -> Int -> (Int, Int)
    countZeroesForStep currentPos move
      | move > 0 =
          let nextPosLinear = currentPos + move
              zeroes = (nextPosLinear `div` 100) - (currentPos `div` 100)
           in (nextPosLinear `mod` 100, zeroes)
      | move < 0 =
          let nextPosLinear = currentPos + move
              zeroes = ((currentPos - 1) `div` 100) - ((nextPosLinear - 1) `div` 100)
           in (nextPosLinear `mod` 100, zeroes)
      | otherwise = (currentPos, 0)

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/01/test"
  puzzle <- readFile "../../../inputs/2025/01/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  putStrLn $ "Test part1: " <> show (part1 testPuzzle) -- 3
  putStrLn $ "Actual part1: " <> show (part1 actualPuzzle) -- 1120
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 6
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 6554
  where
    parse = map toRotation . lines
