type Coords = (Int, Int)

squareArea :: (Num a) => ((a, a), (a, a)) -> a
squareArea ((x1, y1), (x2, y2)) = (dx + 1) * (dy + 1)
  where
    dx = abs (x1 - x2)
    dy = abs (y1 - y2)

part1 :: [Coords] -> Int
part1 poly = maximum [squareArea (p, p') | p <- poly, p' <- poly]

intersects :: Coords -> Coords -> [Coords] -> Bool
intersects (x, y) (x', y') = not . all away . pairz
  where
    pairz (p : ps) = zip (p : ps) (ps ++ [p])
    away ((lx, ly), (lx', ly')) =
      (max lx lx' <= min x x')
        || (min lx lx' >= max x x')
        || (max ly ly' <= min y y')
        || (min ly ly' >= max y y')

part2 :: [Coords] -> Int
part2 poly =
  maximum
    [ squareArea (p, p')
      | p <- poly,
        p' <- poly,
        not (intersects p p' poly)
    ]

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/09/test"
  puzzle <- readFile "../../../inputs/2025/09/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  putStrLn $ "Test part1: " <> show (part1 testPuzzle) -- 50
  putStrLn $ "Actual part1: " <> show (part1 actualPuzzle) -- 4740155680
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 24
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 1543501936
  where
    parse = map sp . lines
    sp :: String -> Coords
    sp line = let (x, y) = break (== ',') line in (read x, read $ tail y)
