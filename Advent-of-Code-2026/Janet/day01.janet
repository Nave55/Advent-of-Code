(defn counts [xs] (seq [[k v] :pairs xs] [k (length v)]))

(defn main [&]
  (def s_vals
    (->> "input/day01.txt"
         (slurp)
         (string/split "\n")
         (map string/trimr)
         (map scan-number)
         (group-by identity)
         (counts)
         (sorted-by |(- ($ 1)))
         (map first)))

  (print "Part 1: " (product (array/slice s_vals 0 3)))
  (print "Part 2: " (product (array/slice s_vals -4))))
