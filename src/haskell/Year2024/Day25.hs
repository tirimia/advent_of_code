import Control.Arrow ((>>>))
import Data.Text qualified as T

type Pins = [Int]
type Key = Pins
type Lock = Pins



main :: IO ()
main = do
  test <- parse <$> readFile "../../../inputs/2024/25/test"
  puzzle <- parse <$> readFile "../../../inputs/2024/25/puzzle"
  print test
  where
    parse :: T.Text -> ([Lock], [Key])
    parse txt = T. txt >>> 
