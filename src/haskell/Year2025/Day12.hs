type GridSize = (Int, Int)

type Puzzle = (GridSize, [Int])

main :: IO ()
main = do
  p1 <- part1 . parse <$> readFile "../../../inputs/2025/12/puzzle"
  putStrLn $ "Actual part1: " <> show p1 -- 541

part1 :: [Puzzle] -> Int
part1 = length . filter (\((w, h), nums) -> w * h >= 9 * sum nums)

parse :: String -> [Puzzle]
parse = map toPuzzle . drop 30 . lines

toPuzzle :: String -> Puzzle
toPuzzle str = ((read w, read h), map read (words numPart))
  where
    (w, rest1) = break (== 'x') str
    (h, rest2) = break (== ':') (drop 1 rest1)
    numPart = drop 1 rest2
