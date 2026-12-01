(defn sort-by-freq [xs] (map first (sorted-by |(- ($ 1)) xs)))
(defn counts [xs] (sort-by-freq (seq [[k v] :pairs xs] [k (length v)])))

(defn main [&]
  (def s_vals
    (->> "input/day01.txt"
         (slurp)
         (string/split "\n")
         (map string/trimr)
         (map scan-number)
         (group-by identity)
         (counts)))

  (print "Part 1: " (product (array/slice s_vals 0 3)))
  (print "Part 2: " (product (array/slice s_vals -4))))
