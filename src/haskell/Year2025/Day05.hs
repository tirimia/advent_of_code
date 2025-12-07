import Data.List

type Range = (Int, Int)

type ID = Int

inRange :: ID -> Range -> Bool
inRange id (lower, upper) = (lower <= id) && (id <= upper)

rangeWidth (lower, upper) = upper - lower + 1

compress :: [Range] -> [Range]
compress = merge . sort
  where
    merge :: [Range] -> [Range]
    merge (r1@(start1, end1) : r2@(start2, end2) : rest)
      | start2 <= end1 + 1 = merge ((start1, max end1 end2) : rest)
      | otherwise = r1 : merge (r2 : rest)
    merge other = other

part1 :: ([Range], [ID]) -> Int
part1 (ranges, ids) = length $ filter (\id -> any (inRange id) ranges) ids

part2 :: ([Range], [ID]) -> Int
part2 (ranges, _) = sum $ map rangeWidth $ compress ranges

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/05/test"
  puzzle <- readFile "../../../inputs/2025/05/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  putStrLn $ "Test part1: " <> show (part1 testPuzzle) -- 3
  putStrLn $ "Actual part1: " <> show (part1 actualPuzzle) -- 694
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 14
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 352716206375547
  where
    parse txt =
      let (rawRanges, _ : rawIds) = span (/= "") $ lines txt
          intoRange str = let (lower, _ : upper) = span (/= '-') str in (read lower, read upper)
       in (map intoRange rawRanges, map read rawIds)
