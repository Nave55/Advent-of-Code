(def input-peg
  ~{:main (split "\n" (+ :seed-line :start-line :pass-line (any :s)))
    :seed-line (* "Seed: " (<- :a+))
    :start-line (* "Password start: " (/ (number :d+) ,dec))
    :pass-line (* "Password length: " (number :d+))})

(defn step-len [l n] (+ l (div (* n (+ n 1)) 2)))
(defn find-n [diff] (math/floor (/ (- (math/sqrt (+ (* 8 diff) 1)) 1) 2)))

(defn char-at [seed target-idx]
  (def l (length seed))
  (var idx target-idx)
  (while (>= idx l)
    (def n (find-n (- idx l)))
    (def offset (- idx (step-len l n)))
    (set idx (- (* 2 n) offset)))
  (seed idx))

(defn solve [seed start pass]
  (def buf @"")
  (for i 0 pass
    (buffer/push-byte buf (char-at seed (+ start i))))
  (string buf))

(defn main [&]
  (def [seed start pass] (peg/match input-peg (slurp "input/day08.txt")))
  (print "Part 1: " (solve seed start pass))
  (print "Part 2: " (solve seed (+ start 100000000000000) pass)))
