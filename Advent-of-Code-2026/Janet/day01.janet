(defn counts [xs]
  (let [mp @{}
        arr @[]]
    (each i xs
      (put mp i (if (mp i) (+ (mp i) 1) 0)))

    (loop [[k v] :pairs mp] (array/push arr [k v]))
    arr))

(defn main [&]
  (def counts
    (->> "input/day01.txt"
         (slurp)
         (string/split "\n")
         (map string/trimr)
         (map scan-number)
         (counts)
         (sorted-by |(- ($ 1)))
         (map first)))

  (print "Part 1: " (product (array/slice counts 0 3)))
  (print "Part 2: " (product (array/slice counts -4))))
