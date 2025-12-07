import Data.Set qualified as Set

type Coord = (Int, Int)

toCoords :: String -> Set.Set Coord
toCoords txt =
  Set.fromList
    [ (col, row)
      | (row, line) <- enumerate (lines txt),
        (col, ch) <- enumerate line,
        ch == '@'
    ]
  where
    enumerate = zip [0 ..]

step :: Set.Set Coord -> Set.Set Coord
step rolls = Set.filter keep rolls
  where
    keep :: Coord -> Bool
    keep (x, y) =
      let dxdy = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
          count = length $ filter (\(dx, dy) -> Set.member (x + dx, y + dy) rolls) dxdy
       in count >= 4

simulate :: Set.Set Coord -> [Set.Set Coord]
simulate = iterate step

part1 :: Set.Set Coord -> Int
part1 rolls = Set.size start - Set.size next
  where
    (start : next : _) = simulate rolls

part2 :: Set.Set Coord -> Int
part2 rolls = Set.size start - Set.size final
  where
    history = simulate rolls
    start = head history
    findStable (x : y : xs) = if x == y then x else findStable (y : xs)
    final = findStable history

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/04/test"
  puzzle <- readFile "../../../inputs/2025/04/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  putStrLn $ "Test part1: " <> show (part1 testPuzzle) -- 13
  putStrLn $ "Actual part1: " <> show (part1 actualPuzzle) -- 1537
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 43
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 8707
  where
    parse = toCoords
