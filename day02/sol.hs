import qualified Data.Map.Strict as Map
import Data.Map.Strict (Map)

data Color = Orange | Yellow | Green | Blue | Violet | Red
  deriving (Enum, Bounded, Eq, Ord, Show, Read)

parseColor :: Char -> Maybe Color
parseColor c = case c of
  'r' -> Just Red
  'o' -> Just Orange
  'y' -> Just Yellow
  'g' -> Just Green
  'b' -> Just Blue
  'v' -> Just Violet
  _ -> Nothing

tally :: (Foldable f, Ord k) => f k -> Map k Int
tally = foldr (\k -> Map.insertWith (+) k 1) Map.empty

distance :: Color -> Color -> Int
distance a b = 1 + countStepsFrom (next a)
  where
    next x = if x == maxBound then minBound else succ x
    countStepsFrom x = length $ takeWhile (/= b) $ iterate next x

solvePart1 :: [Color] -> Int
solvePart1 colors = walkFrom initialColor colors
  where
    initialColor = Red
    walkFrom prev colors = case colors of
      curr:rest -> distance prev curr + walkFrom curr rest
      [] -> 0

solvePart2 :: [Color] -> Int
solvePart2 colors = walkFrom initialColor $ Map.toDescList (tally colors)
  where
    initialColor = Red
    walkFrom prev colorGroups = case colorGroups of
      (curr, count):rest -> distance prev curr + (count - 1) * distance curr curr + walkFrom curr rest
      [] -> 0

main :: IO ()
main = do
  input <- getLine
  case mapM parseColor input of
    Just colors -> do
      putStrLn $ "Part 1: " <> show (solvePart1 colors)
      putStrLn $ "Part 2: " <> show (solvePart2 colors)
    Nothing -> putStrLn "bad input"
