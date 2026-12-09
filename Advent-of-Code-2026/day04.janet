(def q (chr "?"))

(defn valid-period? [barcode l]
  (def n (length barcode))
  (label done
    (for r 0 l
      (var expected nil)
      (var i r)
      (while (< i n)
        (def c (barcode i))
        (when (not= c q)
          (if (nil? expected)
            (set expected c)
            (when (not= c expected)
              (return done false))))
        (+= i l)))
    true))

(defn min-instructions [barcode]
  (def n (length barcode))
  (label done
    (for l 1 (+ 1 n)
      (when (valid-period? barcode l)
        (return done l)))
    n))

(defn part1 [raw]
  (->> (string/split "\n" raw)
       (map string/trim)
       (map min-instructions)
       (sum)))

(defn part2 [raw] (min-instructions (peg/replace-all :s "" raw)))

(defn main [&]
  (def raw (slurp "input/day04.txt"))
  (printf "Part 1: %d\nPart 2: %d" (part1 raw) (part2 raw)))
