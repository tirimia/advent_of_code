import Data.Bifunctor (second)
import Data.Char (isSpace)
import Data.List (transpose)

type Operation = [Int] -> Int

type Column = (Operation, [Int])

isEmpty :: String -> Bool
isEmpty = all isSpace

splitOn :: (a -> Bool) -> [a] -> [[a]]
splitOn pred xs =
  let remaining = dropWhile pred xs
      (chunk, rest) = break pred remaining
   in if null chunk then [] else chunk : splitOn pred rest

extractOperator :: [String] -> (Operation, [String])
extractOperator (first : xs) = (if op == '+' then sum else product, reverse rest : xs)
  where
    (op : rest) = reverse first

normalMath :: String -> [Column]
normalMath txt = map toPuzzle $ transpose $ map words $ lines txt
  where
    toPuzzle xs =
      let (op : nums) = reverse xs
       in (if op == "+" then sum else product, map read nums)

cephalopodMath :: String -> [Column]
cephalopodMath txt = map (second (map read)) grouped
  where
    textColumns = transpose $ lines txt
    grouped = map extractOperator $ splitOn isEmpty textColumns

solve :: [Column] -> Int
solve columns = sum $ map (uncurry ($)) columns

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/06/test"
  puzzle <- readFile "../../../inputs/2025/06/puzzle"
  putStrLn $ "Test part1: " <> show (solve $ normalMath test) -- 4277556
  putStrLn $ "Actual part1: " <> show (solve $ normalMath puzzle) -- 4951502530386
  putStrLn $ "Test part2: " <> show (solve $ cephalopodMath test) -- 3263827
  putStrLn $ "Actual part2: " <> show (solve $ cephalopodMath puzzle) -- 8486156119946
