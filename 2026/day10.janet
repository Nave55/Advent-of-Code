(def dirs [[0 -1] [1 0] [0 1] [-1 0]])

(defn parse-regions [input]
  (def norm (string/replace-all "\r\n" "\n" (string/trim input)))
  (def out @[])
  (loop [block :in (string/split "\n\n" norm)
         :let [lines (filter |(not (empty? $)) (string/split "\n" block))]
         :when (not (empty? lines))]
    (array/push out lines))
  out)

(defn parse-region [lines]
  (def rows (length lines))
  (def cols (length (get lines 0)))
  (def total (* rows cols))
  (def walls (array/new-filled total false))
  (def starts @[])
  (def shelters @[])
  (def s-set (array/new-filled total false))
  (loop [y :range [0 rows]
         :let [row (get lines y)]
         x :range [0 cols]
         :let [c (+ (* y cols) x)]]
    (case (get row x)
      (chr "#") (put walls c true)
      (chr "@") (array/push starts c)
      (chr "S") (do (array/push shelters c) (put s-set c true))))
  (sort starts)
  {:rows rows
   :cols cols
   :total total
   :walls walls
   :starts (tuple ;starts)
   :shelters shelters
   :s-set s-set})

(defn build-step-tables [{:rows rows :cols cols :total total :walls walls}]
  (map (fn [[dx dy]]
         (def arr (array/new-filled total 0))
         (loop [y :range [0 rows]
                x :range [0 cols]
                :let [cell (+ (* y cols) x)
                      nx (+ x dx)
                      ny (+ y dy)]]
           (put arr cell
                (if (and (>= nx 0) (< nx cols)
                         (>= ny 0) (< ny rows)
                         (not (get walls (+ (* ny cols) nx))))
                  (+ (* ny cols) nx)
                  cell)))
         arr)
       dirs))

(defn shelter-dist-grid [{:rows rows :cols cols :total total :walls walls :shelters shelters}]
  (let [dist (array/new-filled total 1000000)
        q @[]]
    (var head 0)
    (loop [s :in shelters]
      (put dist s 0)
      (array/push q s))
    (loop [_ :iterate true
           :while (< head (length q))
           :let [cell (get q head)
                 _ (++ head)
                 nd (+ (get dist cell) 1)
                 x (mod cell cols)
                 y (div cell cols)]]
      (loop [[dx dy] :in dirs
             :let [nx (+ x dx)
                   ny (+ y dy)]
             :when (and (>= nx 0) (< nx cols)
                        (>= ny 0) (< ny rows)
                        (not (get walls (+ (* ny cols) nx))))
             :let [ncell (+ (* ny cols) nx)]
             :when (< nd (get dist ncell))]
        (put dist ncell nd)
        (array/push q ncell)))
    dist))

(defn solve-p1 [{:starts starts} sdist] (reduce |(+ $0 (sdist $1)) 0 starts))
(defn h [st sdist] (reduce |(max $0 (get sdist $1)) 0 st))
(defn goal? [st s-set] (all |(get s-set $) st))

(defn next-distinct-state [st tbl buf]
  (def k (length buf))
  (loop [i :range [0 k]]
    (put buf i (get tbl (get st i))))
  (sort buf)
  (var distinct true)
  (loop [i :range [1 k]
         :while distinct
         :when (= (buf i) (buf (dec i)))]
    (set distinct false))
  (when distinct (tuple ;buf)))

(defn bucket-push [buckets f st]
  (while (<= (length buckets) f) (array/push buckets @[]))
  (array/push (get buckets f) st))

(defn expand-neighbors [st g tables sdist best-g buckets buf]
  (def ng (+ g 1))
  (loop [tbl :in tables
         :let [nxt (next-distinct-state st tbl buf)]
         :when nxt
         :let [prev (get best-g nxt)]
         :when (or (= prev nil) (< ng prev))]
    (put best-g nxt ng)
    (bucket-push buckets (+ ng (h nxt sdist)) nxt)))

(defn solve-p2 [reg tables sdist]
  (def {:starts s0 :s-set s-set} reg)
  (if (goal? s0 s-set)
    0
    (do
      (def best-g @{s0 0})
      (def buckets @[])
      (var cur-f (h s0 sdist))
      (bucket-push buckets cur-f s0)
      (def buf (array/new-filled (length s0) 0))
      (var ans nil)

      (loop [_ :iterate true
             :while (and (< cur-f (length buckets)) (= ans nil))
             :let [b (buckets cur-f)]]
        (if (empty? b)
          (++ cur-f)
          (do
            (def st (array/pop b))
            (def g (- cur-f (h st sdist)))
            (when (= g (get best-g st))
              (if (goal? st s-set)
                (set ans g)
                (expand-neighbors st g tables sdist best-g buckets buf))))))
      ans)))

(defn main [&]
  (def regions (parse-regions (slurp "input/day10.txt")))
  (var p1 1)
  (var p2 1)
  (each lines regions
    (def reg (parse-region lines))
    (def tables (build-step-tables reg))
    (def sdist (shelter-dist-grid reg))
    (*= p1 (solve-p1 reg sdist))
    (*= p2 (solve-p2 reg tables sdist)))
  (print "Part 1: " p1)
  (print "Part 2: " p2))
(def dirs [[0 -1] [1 0] [0 1] [-1 0]])

(defn parse-regions [input]
  (def norm (string/replace-all "\r\n" "\n" (string/trim input)))
  (def out @[])
  (loop [block :in (string/split "\n\n" norm)
         :let [lines (filter |(not (empty? $)) (string/split "\n" block))]
         :when (not (empty? lines))]
    (array/push out lines))
  out)

(defn parse-region [lines]
  (def rows (length lines))
  (def cols (length (get lines 0)))
  (def total (* rows cols))
  (def walls (array/new-filled total false))
  (def starts @[])
  (def shelters @[])
  (def s-set (array/new-filled total false))
  (loop [y :range [0 rows]
         :let [row (get lines y)]
         x :range [0 cols]
         :let [c (+ (* y cols) x)]]
    (case (get row x)
      (chr "#") (put walls c true)
      (chr "@") (array/push starts c)
      (chr "S") (do (array/push shelters c) (put s-set c true))))
  (sort starts)
  {:rows rows
   :cols cols
   :total total
   :walls walls
   :starts (tuple ;starts)
   :shelters shelters
   :s-set s-set})

(defn build-step-tables [{:rows rows :cols cols :total total :walls walls}]
  (map (fn [[dx dy]]
         (def arr (array/new-filled total 0))
         (loop [y :range [0 rows]
                x :range [0 cols]
                :let [cell (+ (* y cols) x)
                      nx (+ x dx)
                      ny (+ y dy)]]
           (put arr cell
                (if (and (>= nx 0) (< nx cols)
                         (>= ny 0) (< ny rows)
                         (not (get walls (+ (* ny cols) nx))))
                  (+ (* ny cols) nx)
                  cell)))
         arr)
       dirs))

(defn shelter-dist-grid [{:rows rows :cols cols :total total :walls walls :shelters shelters}]
  (def dist (array/new-filled total 1000000))
  (def q @[])
  (var head 0)
  (each s shelters
    (put dist s 0)
    (array/push q s))
  (while (< head (length q))
    (def cell (get q head))
    (++ head)
    (def nd (+ (get dist cell) 1))
    (def x (mod cell cols))
    (def y (div cell cols))
    (each [dx dy] dirs
      (def nx (+ x dx))
      (def ny (+ y dy))
      (when (and (>= nx 0) (< nx cols)
                 (>= ny 0) (< ny rows)
                 (not (get walls (+ (* ny cols) nx))))
        (def ncell (+ (* ny cols) nx))
        (when (< nd (get dist ncell))
          (put dist ncell nd)
          (array/push q ncell)))))
  dist)

(defn solve-p1 [{:starts starts} sdist] (reduce |(+ $0 (sdist $1)) 0 starts))
(defn h [st sdist] (reduce |(max $0 (get sdist $1)) 0 st))
(defn goal? [st s-set] (all |(get s-set $) st))

(defn next-distinct-state [st tbl buf]
  (def k (length buf))
  (loop [i :range [0 k]]
    (put buf i (get tbl (get st i))))
  (sort buf)
  (var distinct true)
  (loop [i :range [1 k] :while distinct]
    (when (= (get buf i) (get buf (- i 1)))
      (set distinct false)))
  (when distinct (tuple ;buf)))

(defn bucket-push [buckets f st]
  (while (<= (length buckets) f) (array/push buckets @[]))
  (array/push (get buckets f) st))

(defn expand-neighbors [st g tables sdist best-g buckets buf]
  (def ng (+ g 1))
  (loop [tbl :in tables
         :let [nxt (next-distinct-state st tbl buf)]
         :when nxt
         :let [prev (get best-g nxt)]
         :when (or (= prev nil) (< ng prev))]
    (put best-g nxt ng)
    (bucket-push buckets (+ ng (h nxt sdist)) nxt)))

(defn solve-p2 [reg tables sdist]
  (def {:starts s0 :s-set s-set} reg)
  (if (goal? s0 s-set)
    0
    (do
      (def best-g @{s0 0})
      (def buckets @[])
      (var cur-f (h s0 sdist))
      (bucket-push buckets cur-f s0)
      (def buf (array/new-filled (length s0) 0))
      (var ans nil)

      (while (and (< cur-f (length buckets)) (= ans nil))
        (def b (get buckets cur-f))
        (if (empty? b)
          (++ cur-f)
          (do
            (def st (array/pop b))
            (def g (- cur-f (h st sdist)))
            (when (= g (get best-g st))
              (if (goal? st s-set)
                (set ans g)
                (expand-neighbors st g tables sdist best-g buckets buf))))))
      ans)))

(defn main [&]
  (def regions (parse-regions (slurp "input/day10.txt")))
  (var p1 1)
  (var p2 1)
  (each lines regions
    (def reg (parse-region lines))
    (def tables (build-step-tables reg))
    (def sdist (shelter-dist-grid reg))
    (*= p1 (solve-p1 reg sdist))
    (*= p2 (solve-p2 reg tables sdist)))
  (print "Part 1: " p1)
  (print "Part 2: " p2))
