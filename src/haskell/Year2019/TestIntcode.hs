module TestIntcode where

import Intcode
import Test.HUnit

opcodeTests = test [day5p1] -- [add, mult, halt]
  where
    day5p1 =
      "multiply pos im pos"
        ~: "parseOpcode 1002"
        ~: MkOpcode Multiply Position Immediate Position
        ~=? parseOpcode 1002

tests = test ["opcode" ~: opcodeTests]

main = runTestTT tests

-- where
--   add = "add op" ~: "parseOp 1" ~: Add ~=? parseOp 1
--   mult = "mult op" ~: "parseOp 2" ~: Multiply ~=? parseOp 2
--   halt = "halt op" ~: "parseOp 99" ~: Halt ~=? parseOp 99
