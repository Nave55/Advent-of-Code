import Data.List (group, sort, sortBy)
import Data.Ord (Down (..), comparing)

counts :: [String] -> [(Int, Int)]
counts con =
  [(x, length ttl) | ttl@(x:_) <- group $ sort $ map (read @Int) con]

sortByCountDesc :: [(Int, Int)] -> [(Int, Int)]
sortByCountDesc = sortBy (comparing (Down . snd))

main :: IO ()
main = do
  con <- lines <$> readFile "day01.txt"
  let sortedVals = map fst (sortByCountDesc (counts con))
  print (product (take 3 sortedVals))
  print (product (take 3 (reverse sortedVals)))
