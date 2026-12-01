import Data.List (sortOn)
import qualified Data.Map as M

type Counts = [(Int, Int)]

solve :: Ord c => ((Int, Int) -> c) -> Counts -> String
solve f = show . product . map fst . take 3 . sortOn f

tally :: Ord a => [a] -> [(a, Int)]
tally = M.toList . M.fromListWith (+) . map (,1)

part1 :: Counts -> String
part1 xs = "Part 1: " <> solve (negate . snd) xs

part2 :: Counts -> String
part2 xs = "Part 2: " <> solve snd xs

main = interact $ solveBothParts . tally . map read . lines
  where solveBothParts = unlines . (<*>) [part1, part2] . pure
