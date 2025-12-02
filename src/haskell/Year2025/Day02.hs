{-# LANGUAGE OverloadedStrings #-}

import Data.List

splitOn :: Char -> String -> [String]
splitOn _ "" = []
splitOn c xs =
  let (ys, zs) = break (== c) xs
   in if null zs then [ys] else ys : splitOn c (tail zs)

toRange :: String -> [Int]
toRange input = [start .. finish]
  where
    (s, _ : f) = break (== '-') input
    start = read s
    finish = read f

countDigits :: Int -> Int
countDigits 0 = 0
countDigits n = 1 + countDigits (div n 10)

invalidId id = left == right
  where
    divisor = (10 ^) $ div (countDigits id) 2
    (left, right) = id `divMod` divisor

hasRepeatingPattern :: Int -> Bool
hasRepeatingPattern n = any check [1 .. len `div` 2]
  where
    s = show n
    len = length s

    check k =
      len `mod` k == 0
        && s == take len (cycle (take k s))

part1 :: [Int] -> Int
part1 = solve invalidId

part2 :: [Int] -> Int
part2 = solve hasRepeatingPattern

solve :: (Int -> Bool) -> [Int] -> Int
solve pred = sum . filter pred

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/02/test"
  puzzle <- readFile "../../../inputs/2025/02/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  putStrLn $ "Test part1: " <> show (part1 testPuzzle) -- 1227775554
  putStrLn $ "Actual part1: " <> show (part1 actualPuzzle) -- 54234399924
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 4174379265
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 70187097315
  where
    parse = concatMap toRange . splitOn ','
