(defn parse-btn [raw]
  (def s (string/trim raw))
  (cond
    (= s "oct") [:oct]
    (= s "bksp") [:bksp]
    (string/has-prefix? "*" s) [:mul (scan-number (string/slice s 1))]
    (string/has-prefix? "/" s) [:div (scan-number (string/slice s 1))]
    (string/find "->" s) [:rep ;(string/split "->" s)]
    [:append (scan-number s)]))

(defn extract-buttons [text]
  (def p (peg/compile ~{:main (some (+ (* "[" '(to "]") "]") 1))}))
  (map parse-btn (peg/match p text)))

(defn to-int [s] (or (scan-number s) 0))

(defn step [x btn]
  (match btn
    [:append a] (if (= x 0) a (to-int (string x a)))
    [:mul a] (* x a)
    [:div a] (if (= a 0) 0 (math/floor (/ x a)))
    [:rep a b] (to-int (string/replace-all a b (string x)))
    [:oct] (to-int (string/format "%o" x))
    [:bksp] (div x 10)))

(defn bfs [buttons max-depth cap?]
  (def seen @{0 true})
  (var frontier @[0])
  (var d 0)
  (while (and (next frontier) (or (nil? max-depth) (< d max-depth)))
    (def nxt @[])
    (each v frontier
      (each b buttons
        (def r (step v b))
        (def y (if (and cap? (or (< r 0) (> r 9999))) v r))
        (unless (seen y)
          (put seen y true)
          (array/push nxt y))))
    (set frontier nxt)
    (++ d))
  (reduce + 0 (keys seen)))

(defn main [&]
  (def buttons (extract-buttons (slurp "input/day05.txt")))
  (print "Part 1: " (bfs buttons 3 false))
  (print "Part 2: " (bfs buttons nil true)))
