import Data.Bits (setBit, xor)
import Data.List (foldl', transpose)
import Data.Set qualified as S
import Numeric (readBin)
import System.Exit
import System.Process (readProcess, readProcessWithExitCode)

type Diagram = Int

type Schematic = [[Int]]

type JoltageReq = [Int]

type Machine = (Diagram, Schematic, JoltageReq)

toMachine :: String -> Machine
toMachine line =
  let (diagramRaw : rest) = words line
      (joltagesRaw : schematicsRaw) = reverse rest
      diagramStr = middle diagramRaw
      activeIndices = [i | (i, c) <- zip [0 ..] diagramStr, c == '#']
      diagram = indicesToBinary activeIndices
   in (diagram, map readDigits schematicsRaw, readDigits joltagesRaw)

splitOn :: Char -> String -> [String]
splitOn _ "" = []
splitOn c xs =
  let (ys, zs) = break (== c) xs
   in if null zs then [ys] else ys : splitOn c (tail zs)

binStr :: String -> Int
binStr = fst . head . readBin

indicesToBinary :: [Int] -> Int
indicesToBinary = foldl' setBit 0

middle :: [a] -> [a]
middle [] = []
middle [_] = []
middle xs = init (tail xs)

readDigits = map read . splitOn ',' . middle

indicatorLights :: Int -> [Int] -> Int
indicatorLights desired switches = bfs 0 $ S.fromList [0]
  where
    bfs depth frontier
      | S.member desired frontier = depth
      | otherwise = bfs (depth + 1) nextLayer
      where
        nextLayer = S.fromList [curr `xor` sw | curr <- S.toList frontier, sw <- switches]

part1 :: [Machine] -> Int
part1 = sum . map (\(desired, switches, _) -> indicatorLights desired (map indicesToBinary switches))

solveZ3 :: Machine -> IO Int
solveZ3 (_, btns, target) = do
  let vars = ["x" ++ show i | i <- [0 .. length btns - 1]]
      constraints =
        [ "(assert (= " ++ sumExpr ++ " " ++ show t ++ "))"
          | (counterIdx, t) <- zip [0 ..] target,
            let relevantVars = [vars !! btnIdx | (btnIdx, indices) <- zip [0 ..] btns, counterIdx `elem` indices]
                sumExpr = if null relevantVars then "0" else "(+ " ++ unwords relevantVars ++ ")"
        ]

      costExpr = if null vars then "0" else "(+ " ++ unwords vars ++ ")"

      script =
        unlines $
          ["(set-option :produce-models true)"]
            ++ ["(declare-const " ++ v ++ " Int) (assert (>= " ++ v ++ " 0))" | v <- vars]
            ++ constraints
            ++ [ "(declare-const cost Int)",
                 "(assert (= cost " ++ costExpr ++ "))",
                 "(minimize cost)",
                 "(check-sat)",
                 "(get-objectives)"
               ]

  (exitCode, stdout, stderr) <- readProcessWithExitCode "z3" ["-in"] script

  case exitCode of
    ExitSuccess -> parseOutput stdout
    ExitFailure _ -> if "unsat" `elem` words stdout then return 0 else error ("Z3 Error: " ++ stderr)

parseOutput :: String -> IO Int
parseOutput out
  | "unsat" `elem` ws = return 0
  | otherwise = return $ extractCost ws
  where
    ws = words $ map (\c -> if c `elem` "()" then ' ' else c) out

    extractCost [] = 0
    extractCost ("cost" : v : _) = read v
    extractCost (_ : xs) = extractCost xs

part2 :: [Machine] -> IO Int
part2 machines = sum <$> mapM solveZ3 machines

main :: IO ()
main = do
  test <- parse <$> readFile "../../../inputs/2025/10/test"
  puzzle <- parse <$> readFile "../../../inputs/2025/10/puzzle"
  putStrLn $ "Test part1: " <> show (part1 test) -- 7
  putStrLn $ "Actual part1: " <> show (part1 puzzle) -- 441
  p2 <- part2 test
  p2a <- part2 puzzle
  putStrLn $ "Test part2: " <> show p2 -- 33
  putStrLn $ "Actual part2: " <> show p2a --
  where
    parse = map toMachine . lines
