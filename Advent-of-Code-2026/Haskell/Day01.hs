import Data.List (group, sort, sortOn)
import Data.Ord (Down (..), comparing)

counts :: [String] -> [(Int, Int)]
counts con =
  [(x, length ttl) | ttl@(x:_) <- group $ sort $ map (read @Int) con]

sortByFreq :: [(Int, Int)] -> [Int]
sortByFreq = map fst . sortOn (Down . snd)

main :: IO ()
main = do
  con <- lines <$> readFile "day01.txt"
  let sortedVals = sortByFreq $ counts con
  print (product (take 3 sortedVals))
  print (product (take 3 (reverse sortedVals)))
