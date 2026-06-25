import Data.List
import Intcode

main :: IO ()
main = do
  machine <- fromFile "../../../inputs/2019/07/puzzle"
