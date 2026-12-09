(defn add-edge [adj a b]
  (when (and a b (not= a b))
    (unless (adj a) (put adj a @{}))
    (put (adj a) b {})))

(def line-peg
  (peg/compile
    ~{:num (/ (<- :d+) ,scan-number)
      :main (* :s* :num :s* "-" :s* (some (* :num (? (* :s* "," :s*)))))}))

(defn parse-graph [input]
  (def adj @{})
  (each line (string/split "\n" input)
    (when-let [[u & vs] (peg/match line-peg line)]
      (each v vs
        (add-edge adj u v)
        (add-edge adj v u))))
  adj)

(defn build-grid [adj]
  (def n (math/round (math/sqrt (length adj))))

  (def pos @{})
  (def grid @{})

  (defn place [node r c]
    (put pos node [r c])
    (put grid [r c] node))

  (def corner (find |(= (length (adj $)) 2) (keys adj)))
  (place corner 0 0)

  (var curr corner)
  (for c 1 n
    (def next-node
      (find |(and (nil? (pos $)) (<= (length (adj $)) 3))
            (keys (adj curr))))
    (place next-node 0 c)
    (set curr next-node))

  (for r 1 n
    (for c 0 n
      (def above (grid [(- r 1) c]))
      (def below (find |(nil? (pos $)) (keys (adj above))))
      (place below r c)))

  {:pos pos :grid grid :size n})

(defn solve-affine [p1 t1 p2 t2 p3 t3]
  (def [[r1 c1] [x1 y1]] [p1 t1])
  (def [[r2 c2] [x2 y2]] [p2 t2])
  (def [[r3 c3] [x3 y3]] [p3 t3])

  (def [dr1 dc1 dr2 dc2] [(- r2 r1) (- c2 c1) (- r3 r1) (- c3 c1)])
  (def [dx1 dy1 dx2 dy2] [(- x2 x1) (- y2 y1) (- x3 x1) (- y3 y1)])

  (def det (- (* dr1 dc2) (* dr2 dc1)))
  (def ax (/ (- (* dx1 dc2) (* dx2 dc1)) det))
  (def bx (/ (- (* dr1 dx2) (* dr2 dx1)) det))
  (def ay (/ (- (* dy1 dc2) (* dy2 dc1)) det))
  (def by (/ (- (* dr1 dy2) (* dr2 dy1)) det))

  (fn [[r c]]
    (def [dr dc] [(- r r1) (- c c1)])
    [(math/round (+ x1 (* ax dr) (* bx dc)))
     (math/round (+ y1 (* ay dr) (* by dc)))]))

(defmacro time-it [label & body]
  (def $t0 (gensym))
  (def $res (gensym))
  (def $ms (gensym))
  ~(do
     (def ,$t0 (os/clock :monotonic))
     (def ,$res (do ,;body))
     (def ,$ms (* 1000 (- (os/clock :monotonic) ,$t0)))
     (printf "%s: %.3f ms" ,label ,$ms)
     ,$res))

(defn main [& args]
  (time-it "Day 6 speed"
           (def input (slurp "input/day06.txt"))
           (def targets @{1 [47 30]
                          2 [29 59]
                          3 [56 35]})

           (def adj (parse-graph input))
           (def {:pos pos :grid grid :size n} (build-grid adj))

           (def mid (div n 2))
           (print "Part 1: " (grid [mid mid]))

           (def transform
             (solve-affine (pos 1) (targets 1)
                           (pos 2) (targets 2)
                           (pos 3) (targets 3)))
           (def [x y] (transform (pos 2026)))
           (printf "Part 2: %d,%d" x y)))
