{-# LANGUAGE OverloadedStrings #-}

module Intcode (Mode (..), Instruction (..), parseOpcode, newMachine, fromFile, withInput, withNounVerb, goTillHalt, firstNum, mOutput, Opcode (..)) where

import Data.List (find)
import Data.Map qualified as M
import Data.Maybe (fromJust, isJust)
import Data.Text qualified as T

data Instruction = Add | Multiply | Input | Output | JumpIfTrue | JumpIfFalse | LessThan | Equals | Halt
  deriving (Show, Eq)

data Mode = Position | Immediate
  deriving (Show, Eq)

-- $> Data.List.permutations [1..5]

parseMode :: (Eq a, Num a, Show a) => a -> Mode
parseMode i =
  case i of
    0 -> Position
    1 -> Immediate
    other -> error $ "unknown parameter mode code " <> show other

data Opcode = MkOpcode
  { oInstruction :: Instruction,
    oModeFirst :: Mode,
    oModeSecond :: Mode,
    oModeThird :: Mode
  }
  deriving (Show, Eq)

parseOpcode :: Int -> Opcode
parseOpcode i = MkOpcode inst fMode sMode tMode
  where
    tMode = parseMode $ i `div` 10000
    sMode = parseMode $ i `div` 1000 `mod` 10
    fMode = parseMode $ i `div` 100 `mod` 10
    inst = parseOp $ i `mod` 100

parseOp :: Int -> Instruction
parseOp i =
  case i of
    1 -> Add
    2 -> Multiply
    3 -> Input
    4 -> Output
    5 -> JumpIfTrue
    6 -> JumpIfFalse
    7 -> LessThan
    8 -> Equals
    99 -> Halt
    other -> error $ "Unknown opcode " <> show other

data Machine = MkMachine
  { mState :: M.Map Int Int,
    mIndex :: Int,
    mIsHalted :: Bool,
    mInput :: [Int],
    mOutput :: Maybe Int
  }
  deriving (Show)

newMachine :: [Int] -> Machine
newMachine nums =
  MkMachine
    { mState = M.fromList $ zip [0 ..] nums,
      mIndex = 0,
      mIsHalted = False,
      mInput = [],
      mOutput = Nothing
    }

withInput :: [Int] -> Machine -> Machine
withInput input m = m {mInput = input}

fromFile :: String -> IO Machine
fromFile file = newMachine . map (read . T.unpack) . T.splitOn "," . T.pack <$> readFile file

firstNum :: Machine -> Int
firstNum = (M.! 0) . mState

stepMachine :: Machine -> Machine
stepMachine prev@MkMachine {mState, mIndex, mIsHalted, mInput, mOutput} = next
  where
    MkOpcode {oInstruction, oModeFirst, oModeSecond, oModeThird} = parseOpcode $ mState M.! mIndex
    first = (if oModeFirst == Position then (mState M.!) else id) (mState M.! (mIndex + 1))
    second = (if oModeSecond == Position then (mState M.!) else id) (mState M.! (mIndex + 2))
    third = (if oModeThird == Position then (mState M.!) else id) (mState M.! (mIndex + 3))
    next = case oInstruction of
      Add ->
        prev
          { mState = M.insert resultPos (first + second) mState,
            mIndex = mIndex + 4
          }
        where
          resultPos = mState M.! (mIndex + 3)
      Multiply -> prev {mState = M.insert resultPos (first * second) mState, mIndex = mIndex + 4}
        where
          resultPos = mState M.! (mIndex + 3)
      Input ->
        prev
          { mState = M.insert storeAt val mState,
            mInput = remaining,
            mIndex = mIndex + 2
          }
        where
          (val : remaining) = mInput
          storeAt = mState M.! (mIndex + 1)
      Output -> prev {mOutput = Just new, mIndex = mIndex + 2}
        where
          valFrom = mState M.! (mIndex + 1)
          new = mState M.! valFrom
      JumpIfTrue -> prev {mIndex = if first /= 0 then second else mIndex + 3}
      JumpIfFalse -> prev {mIndex = if first == 0 then second else mIndex + 3}
      LessThan -> prev {mState = M.insert register val mState, mIndex = mIndex + 4}
        where
          register = mState M.! (mIndex + 3)
          val = if first < second then 1 else 0
      Equals -> prev {mState = M.insert register val mState, mIndex = mIndex + 4}
        where
          register = mState M.! (mIndex + 3)
          val = if first == second then 1 else 0
      Halt -> prev {mIsHalted = True, mIndex = mIndex + 1}

goTillHalt :: Machine -> Machine
goTillHalt = fromJust . find mIsHalted . iterate stepMachine

goTillOutput :: Machine -> Machine
goTillOutput = fromJust . find (isJust . mOutput) . iterate stepMachine

withNounVerb :: Int -> Int -> Machine -> Machine
withNounVerb noun verb m@MkMachine {mState = state} = m {mState = M.insert 2 verb (M.insert 1 noun state)}
