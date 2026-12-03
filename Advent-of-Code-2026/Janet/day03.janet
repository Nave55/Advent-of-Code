(defn parse-grid [input]
  (def rows (length input))
  (def cols (if (> rows 0) (length (input 0)) 0))
  (def pts @[])
  (def grid @{})
  (loop [x :range [0 rows] :let [row (input x)]
         y :range [0 (length row)]
         :when (= (row y) 35)]
    (def pt [x y])
    (array/push pts pt)
    (put grid pt true))
  {:pts pts :grid grid :rows rows :cols cols})

(defn has-pt? [{:grid grid :rows rows :cols cols} x y]
  (and (>= x 0) (< x rows) (>= y 0) (< y cols) (get grid [x y])))

(defn pt1 [state]
  (var total 0)
  (def {:pts pts :rows rows} state)
  (def n-pts (length pts))
  (loop [i :range [0 n-pts] :let [[x y] (pts i)]
         j :range [(+ i 1) n-pts] :let [[x2 y2] (pts j)]
         :when (and (= x x2) (> y2 y))]
    (def n (- y2 y))
    (def x3 (+ x n))
    (when (and (< x3 rows)
               (has-pt? state x3 y)
               (has-pt? state x3 y2))
      (++ total)))
  (print "Part 1: " total)
  total)

(defn pt2 [state]
  (def {:pts pts} state)
  (def n (length pts))
  (var diags 0)
  (loop [i :range [0 n] :let [[x1 y1] (pts i)]
         j :range [(+ i 1) n] :let [[x2 y2] (pts j)]
         :let [dx (- x2 x1) dy (- y2 y1)]
         :when (and (= (band dx 1) (band dy 1))
                    (or (not= dx 0) (not= dy 0)))]
    (def mx (/ (+ x1 x2) 2))
    (def my (/ (+ y1 y2) 2))
    (def hx (/ dx 2))
    (def hy (/ dy 2))
    (when (and (has-pt? state (- mx hy) (+ my hx))
               (has-pt? state (+ mx hy) (- my hx)))
      (++ diags)))
  (def total (div diags 2))
  (print "Part 2: " total)
  total)

(defn main [&]
  (def state
    (->> "input/day03.txt"
         (slurp)
         (string/trim)
         (string/split "\n")
         (map string/trimr)
         (parse-grid)))
  (pt1 state)
  (pt2 state))
