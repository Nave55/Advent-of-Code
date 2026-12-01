(defn rle [xs]
  (def out @[])
  (loop [x :in xs
         :let [n (length out)
               prev (if (> n 0) (out (- n 1)) nil)]]
    (if (and prev (= (prev 0) x))
      (set (out (- n 1)) [(prev 0) (+ (prev 1) 1)])
      (array/push out [x 1])))
  out)

(defn day1 [&]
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

(defn main [&] (day1))
