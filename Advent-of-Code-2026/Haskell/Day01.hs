import Data.List (group, sort, sortOn)
import Data.Ord (Down (..))

sortByFreq :: [(Int, Int)] -> [Int]
sortByFreq = map fst . sortOn (Down . snd)

counts :: [String] -> [Int]
counts con =
  sortByFreq [(x, length ttl) | ttl@(x:_) <- group $ sort $ map read con]

main :: IO ()
main = do
  sortedVals <- counts . lines <$> readFile "day01.txt"
  putStrLn $ "Part 1: " ++ show (product (take 3 sortedVals))
  putStrLn $ "Part 2: " ++ show (product (take 3 (reverse sortedVals)))
