import qualified Data.IntMap.Strict as IntMap
import Data.IntMap.Strict (IntMap)

type Input = [String]
type Pattern = IntMap (Maybe Char)

shortestRepeatingLength :: String -> Int
shortestRepeatingLength xs = go 1
  where
    initialPattern :: Int -> Pattern
    initialPattern n = IntMap.fromList [(i, Nothing) | i <- [1..n]]

    go :: Int -> Int
    go n = case attempt (initialPattern n) $ zip (cycle [1..n]) xs of
      False -> go (n+1)
      True -> n

    attempt :: Pattern -> [(Int, Char)] -> Bool
    attempt _ [] =
      True
    attempt patt ((_, '?'):rest) =
      attempt patt rest
    attempt patt ((idx, c):rest) =
      case IntMap.findWithDefault Nothing idx patt of
        Just v | v /= c -> False
        _ -> attempt (IntMap.insert idx (Just c) patt) rest

solvePart1 :: Input -> Int
solvePart1 = sum . map shortestRepeatingLength

solvePart2 :: Input -> Int
solvePart2 = shortestRepeatingLength . concat

main :: IO ()
main = do
  input <- lines <$> getContents
  putStrLn $ "Part 1: " <> show (solvePart1 input)
  putStrLn $ "Part 2: " <> show (solvePart2 input)
