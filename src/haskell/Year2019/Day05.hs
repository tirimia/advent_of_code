import Intcode

main :: IO ()
main = do
  machine <- fromFile "../../../inputs/2019/05/puzzle"
  putStrLn $ "Part 1: " <> runWith 1 machine -- 7566643
  putStrLn $ "Part 2: " <> runWith 5 machine -- 9265694
  where
    runWith code =
      show . mOutput . goTillHalt . withInput [code]
