import Control.Arrow (second, (&&&))
import Data.List (elemIndex, unfoldr)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe)
import Data.Set qualified as Set

type Coord = (Int, Int)

newtype Beams = Beams (Set.Set Coord)
  deriving (Show)

newtype Splitters = Splitters (Set.Set Coord)
  deriving (Show)

type Collisions = Int

type Puzzle = (Coord, Splitters)

getSplitters :: String -> Splitters
getSplitters txt =
  Splitters $
    Set.fromList
      [ (col, row)
        | (row, line) <- enumerate (lines txt),
          (col, ch) <- enumerate line,
          ch == '^'
      ]
  where
    enumerate = zip [0 ..]

getSeedBeam :: String -> Coord
getSeedBeam txt = (col, row)
  where
    col = fromMaybe undefined $ elemIndex 'S' txt
    row = 1

neighbors :: (Num a) => (a, b) -> [(a, b)]
neighbors (col, row) = [(col + 1, row), (col - 1, row)]

furthestSplitter :: Splitters -> Int
furthestSplitter (Splitters s) = maximum $ Set.map snd s

advance :: Splitters -> Beams -> (Collisions, Beams)
advance (Splitters splitters) (Beams beams) = (Set.size splitterCollisions, Beams beams')
  where
    hitsSplitter = flip Set.member splitters
    advancedBeams = Set.map (second (+ 1)) beams
    (splitterCollisions, freeBeams) = Set.partition hitsSplitter advancedBeams
    splitBeams = foldMap (Set.fromList . neighbors) splitterCollisions
    beams' = Set.union freeBeams splitBeams

part1 :: Machine -> Int
part1 (beam, splitters) = sum collisions
  where
    stopAt = furthestSplitter splitters
    step = advance splitters
    beams = Beams $ Set.fromList [beam]
    collisions = take stopAt $ unfoldr (Just . step) beams

part2 :: Machine -> Int
part2 (beam, splitters@(Splitters sp)) = 1 + tachyon beam
  where
    stopAt = furthestSplitter splitters
    cache = Map.fromSet calculateSplitterResult sp
    calculateSplitterResult = (+ 1) . sum . map tachyon . neighbors
    tachyon b@(col, row)
      | row > stopAt = 0
      | Set.member b sp = cache Map.! b
      | otherwise = tachyon (col, row + 1)

main :: IO ()
main = do
  test <- readFile "../../../inputs/2025/07/test"
  puzzle <- readFile "../../../inputs/2025/07/puzzle"
  let testPuzzle = parse test
      actualPuzzle = parse puzzle
  print testPuzzle
  putStrLn $ "Test part1: " <> show (part1 testPuzzle) -- 21
  putStrLn $ "Actual part1: " <> show (part1 actualPuzzle) -- 1581
  putStrLn $ "Test part2: " <> show (part2 testPuzzle) -- 40
  putStrLn $ "Actual part2: " <> show (part2 actualPuzzle) -- 73007003089792
  where
    parse = getSeedBeam &&& getSplitters
