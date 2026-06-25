maximumBy :: (Ord b) => (a -> b) -> [a] -> a
maximumBy valueGen (x : xs) = mb' (valueGen x, x) xs
  where
    mb' curr@(highscore, winner) (y : ys) = let yVal = valueGen y in mb' (if yVal > highscore then (yVal, y) else curr) ys
    mb' (_, winner) [] = winner

-- >>> maximumBy (^2) [(-300), 2]
-- -300
