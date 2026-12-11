(def peg
  ~{:ws (any (set " \t\r"))
    :word (some (+ (range "az" "AZ" "09") "_"))
    :num (number (* (opt (set "+-")) (some :d)))
    :add (group (* (constant :add) :word :ws "=" :ws :word :ws "+" :ws :num))
    :sub (group (* (constant :sub) :word :ws "=" :ws :num :ws "-" :ws :word))
    :instr (choice :add :sub)
    :op (<- (some (set "!=<>")))
    :cond (group (* :ws "if" :ws :word :ws :op :ws :num))
    :line (group (* :ws :instr (+ :cond (constant nil)) :ws -1))
    :blank (* :ws -1)
    :main (split "\n" (+ :blank :line))})

(defn step-forward [acc [[op val] cond-spec]]
  (def should-run
    (if cond-spec
      (let [[cop y] cond-spec]
        (case cop
          "<" (< acc y)
          ">" (> acc y)))
      true))

  (if should-run
    (case op
      :add (+ acc val)
      :sub (- val acc))
    acc))

(defn run-forward [instrs initial-acc] (reduce step-forward initial-acc instrs))

(defn push-merged [out lo hi]
  (if (empty? out)
    (array/push out @[lo hi])
    (let [[p-lo p-hi] (last out)]
      (if (<= lo (+ p-hi 1))
        (put out (- (length out) 1) @[p-lo (max p-hi hi)])
        (array/push out @[lo hi])))))

(defn merge-sorted-intervals [a b]
  (def na (length a))
  (def nb (length b))
  (def merged @[])
  (var i 0)
  (var j 0)

  (while (or (< i na) (< j nb))
    (def [lo hi]
      (if (or (= j nb)
              (and (< i na) (<= (get (get a i) 0) (get (get b j) 0))))
        (do (++ i) (get a (- i 1)))
        (do (++ j) (get b (- j 1)))))
    (push-merged merged lo hi))

  merged)

(defn step-backward [intervals [[op val] cond-spec]]
  (def [true-lo true-hi false-lo false-hi]
    (if cond-spec
      (let [[cop y] cond-spec]
        (case cop
          "<" [math/-inf (- y 1) y math/inf]
          ">" [(+ y 1) math/inf math/-inf y]))
      [math/-inf math/inf nil nil]))

  (def n (length intervals))
  (def executed @[])
  (def skipped @[])

  (loop [i :range [0 n]]
    (let [exec-idx (if (= op :sub) (- n i 1) i)
          [out-lo out-hi] (get intervals exec-idx)
          [pre-lo pre-hi] (case op
                            :add [(- out-lo val) (- out-hi val)]
                            :sub [(- val out-hi) (- val out-lo)])
          lo (max pre-lo true-lo)
          hi (min pre-hi true-hi)]
      (when (<= lo hi) (array/push executed @[lo hi])))

    (when cond-spec
      (let [[out-lo out-hi] (get intervals i)
            lo (max out-lo false-lo)
            hi (min out-hi false-hi)]
        (when (<= lo hi)
          (array/push skipped @[lo hi])))))

  (cond
    (empty? executed) skipped
    (empty? skipped) executed
    (merge-sorted-intervals executed skipped)))

(defn count-valid-inputs [instrs target]
  (def n (length instrs))
  (var intervals @[@[target target]])

  (for i 0 n
    (set intervals (step-backward intervals (get instrs (- n i 1)))))
  (reduce (fn [total [lo hi]] (+ total (- hi lo) 1)) 0 intervals))

(defn main [&]
  (def instrs (peg/match peg (slurp "input/day11.txt")))
  (print "Part 1: " (run-forward instrs 2026))
  (print "Part 2: " (count-valid-inputs instrs 2026)))
