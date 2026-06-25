import Data.List (foldl', intersect, length, nub, partition, sort, sortBy)
import Data.Ord
import Data.Set qualified as S

type Coords = [Float]

pairs :: [a] -> [(a, a)]
pairs (x : xs) = map (x,) xs ++ pairs xs
pairs [] = []

euclideanDistance :: (Coords, Coords) -> Float
euclideanDistance (p1, p2) = sqrt $ sum $ zipWith (\x y -> (x - y) ^ 2) p1 p2

joinOverlaps :: (Eq a) => [[a]] -> [[a]]
joinOverlaps = foldr merge []
  where
    merge row acc =
      let (overlaps, others) = partition (\x -> not (null (row `intersect` x))) acc
       in nub (row ++ concat overlaps) : others

link :: [Coords] -> [[Coords]]
link = map (\(a, b) -> [a, b]) . sortBy (\a b -> compare (euclideanDistance a) (euclideanDistance b)) . pairs

part1 :: Int -> [Coords] -> Int
part1 count coords = product . take 3 . sortBy (comparing Down) . map length . joinOverlaps . take count $ link coords

part2 :: [Coords] -> Int
part2 coords = solve initialSets sortedPairs
  where
    initialSets = [[c] | c <- coords]
    sortedPairs = link coords

    solve :: [[Coords]] -> [[Coords]] -> Int
    solve currentSets (edge : rest) =
      let (overlaps, others) = partition (\s -> not (null (s `intersect` edge))) currentSets
          newGroup = nub (edge ++ concat overlaps)
          newSets = newGroup : others
       in if length newSets == 1
            then multipliedXs edge
            else solve newSets rest
    multipliedXs ((x1 : _) : (x2 : _) : _) = round x1 * round x2
    multipliedXs _ = error "don't try this with more than 2 elements"

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/08/test"
  puzzle <- readFile "../../../inputs/2025/08/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  -- putStrLn $ "Test part1: " <> show (part1 10 testPuzzle) -- 40
  -- putStrLn $ "Actual part1: " <> show (part1 1000 actualPuzzle) -- 96672
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 25272
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 22517595
  where
    parse = map (map read . splitOn ',') . lines
    splitOn :: Char -> String -> [String]
    splitOn _ "" = []
    splitOn c xs =
      let (ys, zs) = break (== c) xs
       in if null zs then [ys] else ys : splitOn c (tail zs)
