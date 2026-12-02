(def input (slurp "input/day02.txt"))
(def colors {"r" 0 "o" 1 "y" 2 "g" 3 "b" 4 "v" 5})

(defn step-dist [cur target]
  (def d (mod (- target cur) 6))
  (if (= d 0) 6 d))

(defn pt1 [&]
  (var cur 0)
  (var dist 0)
  (each b input
    (def target (colors (string/from-bytes b)))
    (+= dist (step-dist cur target))
    (set cur target))
  (print "Part 1: " dist))

(defn pt2 [&]
  (def counts (frequencies (map |(colors (string/from-bytes $)) input)))
  (def best-c (max-of (keys counts)))
  (var cur 0)
  (var total 0)

  (repeat (length input)
    (var best-d 0)
    (var pick nil)
    (eachp [c n] counts
      (when (> n 0)
        (def d (step-dist cur c))
        (when (> d best-d)
          (set best-d d)
          (set pick c))))
    (update counts pick dec)
    (+= total best-d)
    (set cur pick))
  (print "Part 2: " total))

(defn main [&] (pt1) (pt2))
