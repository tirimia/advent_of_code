import Data.List (concat, nub, partition, subsequences)
import Data.Map qualified as M
import Data.Maybe (mapMaybe)
import Data.Set qualified as S

data Conversion = Converted | NotConverted
  deriving (Eq)

data Transformation = Transformed | NotTransformed
  deriving (Eq)

part1 :: M.Map String [String] -> Int
part1 devices = go ["you"] 0
  where
    go :: [String] -> Int -> Int
    go [] acc = acc
    go paths acc =
      let (outs, remainder) = partition (== "out") paths
       in go (concat $ mapMaybe (`M.lookup` devices) remainder) (acc + length outs)

-- decodedTransformed :: [String] -> Bool
-- decodedTransformed = liftA2 (&&) (elem "dac") (elem "fft")

main :: IO ()
main = do
  test <- parse <$> readFile "../../../inputs/2025/11/test"
  test2 <- parse <$> readFile "../../../inputs/2025/11/test2"
  puzzle <- parse <$> readFile "../../../inputs/2025/11/puzzle"
  putStrLn $ "Test part1: " <> show (part1 test) -- 5
  putStrLn $ "Actual part1: " <> show (part1 puzzle) -- 590
  putStrLn $ "Test part2: " <> show (part2 test2) -- 2
  putStrLn $ "Actual part2: " <> show (part2 puzzle) -- 319473830844560
  where
    parse txt = M.fromList $ map entry $ lines txt
    entry (a : b : c : _ : _ : outputs) = ([a, b, c], words outputs)

part2 :: M.Map String [String] -> Int
part2 devices = countConstrainedPaths devices "svr" "out" $ S.fromList ["fft", "dac"]

type Node = String

type Required = S.Set Node

type CacheKey = (Node, Required)

countConstrainedPaths :: M.Map Node [Node] -> Node -> Node -> S.Set Node -> Int
countConstrainedPaths devices start end others =
  memo M.! (start, others)
  where
    allNodes :: [Node]
    allNodes = nub $ M.keys devices ++ concat (M.elems devices)

    allSubsets :: [Required]
    allSubsets = map S.fromList $ subsequences (S.toList others)

    memo :: M.Map CacheKey Int
    memo =
      M.fromList
        [ ((n, req), solve n req)
          | n <- allNodes,
            req <- allSubsets
        ]

    solve :: Node -> Required -> Int
    solve here required =
      let remaining = S.delete here required
       in if here == end
            then if S.null remaining then 1 else 0
            else
              let neighbors = M.findWithDefault [] here devices
               in sum [memo M.! (mid, remaining) | mid <- neighbors]
