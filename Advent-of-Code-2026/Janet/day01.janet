(defn rle [xs]
  (let [mp @{}
        arr @[]]
    (each i xs
      (if (mp i)
        (put mp i (+ (mp i) 1))
        (put mp i 1)))

    (loop [[k v] :pairs mp] (array/push arr [k v]))
    arr))

(defn main [&]
  (def counts
    (->> "input/day01.txt"
         (slurp)
         (string/split "\n")
         (map string/trimr)
         (filter |(not (empty? $)))
         (map scan-number)
         (sort)
         (rle)
         (sorted-by |(- ($ 1)))
         (map first)))

  (print "Part 1: " (product (array/slice counts 0 3)))
  (print "Part 2: " (product (array/slice counts -4))))
