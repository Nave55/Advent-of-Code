import Data.List (foldl', group, maximumBy, sort)
import Data.Ord (comparing)

colors :: Char -> Int
colors 'r' = 0
colors 'o' = 1
colors 'y' = 2
colors 'g' = 3
colors 'b' = 4
colors 'v' = 5
colors _   = error "invalid color"

frequency :: Ord a => [a] -> [(a, Int)]
frequency = map (\g@(x:_) -> (x, length g)) . group . sort

stepDist :: Int -> Int -> Int
stepDist cur target =
  case (target - cur) `mod` 6 of
    0 -> 6
    d -> d

totalDist :: Int -> [Int] -> Int
totalDist start = snd . foldl' step (start, 0)
  where
    step (cur, acc) target = (target, acc + stepDist cur target)

decrement :: Eq a => a -> [(a, Int)] -> [(a, Int)]
decrement target = map (\(k, n) -> if k == target then (k, max 0 (n - 1)) else (k, n))

pt1 :: String -> Int
pt1 input = totalDist 0 (map colors (filter (`elem` "roygbv") input))

pt2 :: String -> Int
pt2 input = totalDist 0 (go 0 initCounts)
  where
    initCounts = frequency (map colors input)

    go cur cs =
      case [ c | (c, n) <- cs, n > 0 ] of
        []    -> []
        avail ->
          let chosen = fst $ maximumBy (comparing snd) [ (c, stepDist cur c) | c <- avail ]
          in chosen : go chosen (decrement chosen cs)

main :: IO ()
main = do
  input <- readFile "day02.txt"
  putStrLn $ "Part 1: " ++ show (pt1 input)
  putStrLn $ "Part 2: " ++ show (pt2 input)
