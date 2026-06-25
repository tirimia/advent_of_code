{-# LANGUAGE OverloadedStrings #-}

module Day02 where

import Data.Text qualified as T
import Intcode

main :: IO ()
main = do
  machine <- fromFile "../../../inputs/2019/02/puzzle"
  putStrLn $ "Part 1: " <> (show . p1) machine -- 6568671
  putStrLn $ "Part 2: " <> (show . p2) machine -- 3951
  where
    getRes n v = firstNum . goTillHalt . withNounVerb n v
    p1 = getRes 12 2
    p2 m =
      head $ [100 * n + v | n <- [0 .. 99], v <- [0 .. 99], getRes n v m == 19690720]
