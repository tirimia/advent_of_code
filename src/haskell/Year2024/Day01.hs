{-# LANGUAGE ParallelListComp #-}

import Data.IntMap (fromListWith)
import Data.IntMap.Lazy (findWithDefault)
import Data.List (foldl', sort)
import Distribution.Compat.Prelude (readMaybe)

safeSum :: [Int] -> Int
safeSum = foldl' (+) 0

asTuple :: (Show b) => [b] -> (b, b)
asTuple (first : second : _) = (first, second)
asTuple malformed =
  error $
    "Malformed tuple candidate :'" <> show malformed <> "'"

main :: IO ()
main = do
  file <- readFile "../../../inputs/2024/01/puzzle"
  let (first, second) = unzip . map (asTuple . map read . words) $ lines file
      p1 :: Int
      p1 = safeSum [abs (x - y) | x <- sort first | y <- sort second]

      counts = fromListWith (+) . map (,1) $ second
      p2 :: Int
      p2 = safeSum [x * findWithDefault 0 x counts | x <- first]
   in putStrLn $ "p1: " <> show p1 <> " p2: " <> show p2
