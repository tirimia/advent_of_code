import Data.Monoid (All (All), Any (Any), getAll, getAny)
import Data.Traversable (for)

type Level = Int

type Report = [Level]

type ReportPredicate = Report -> Bool

differences = zipWith (-) <*> tail

isMonotonic :: ReportPredicate
isMonotonic = anyOf [all (> 0), all (< 0)] . differences

differencesAppropriate :: ReportPredicate
differencesAppropriate = all (\v -> abs v `elem` [1, 2, 3]) . differences

isSafe :: ReportPredicate
isSafe = allOf [differencesAppropriate, isMonotonic]

isSortaSafe :: ReportPredicate
isSortaSafe = anyOf [isSafe, const False]

combos :: Report -> [Report]
combos report = _ [0 .. (length report)]

allOf :: [a -> Bool] -> a -> Bool
allOf = flip $ all . flip id

allO :: (Foldable t, Functor t) => t (p -> Bool) -> p -> Bool
allO preds x = all ($ x) preds

anyOf :: [a -> Bool] -> a -> Bool
anyOf = flip $ any . flip id

main :: IO ()
main = do
  file <- readFile "../../../inputs/2024/02/puzzle"
  let reports :: [Report]
      reports = map (map read . words) $ lines file
      p1 :: Int
      p1 = length $ filter isSafe reports
      p2 :: Int
      p2 = length $ filter isSortaSafe reports
   in putStrLn $ "p1: " <> show p1 <> " p2: " <> show p2
