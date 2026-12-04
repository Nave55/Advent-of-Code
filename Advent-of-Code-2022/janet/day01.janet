(defn main [& args]
  (def arr
    (->> "input/day1.txt"
         (slurp)
         (string/split "\n")
         (map string/trimr)
         (map |(if (= $ "") 0 (scan-number $)))
         (partition-by |(> $ 0))
         (filter |(> (first $) 0))
         (map sum)
         (sort-by -)))

  (print "Part 1: " (arr 0))
  (print "Part 2: " (sum (array/slice arr 0 3))))
