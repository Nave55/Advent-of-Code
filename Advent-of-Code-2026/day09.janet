# Hamiltonian cycle with backtracking spaghetti code

(def mask-of {(chr "#") -1 (chr ".") 0 (chr "|") 3 (chr "-") 12
              (chr "F") 10 (chr "7") 6 (chr "L") 9 (chr "J") 5})
(def time-of {3 2 12 3 10 5 6 7 9 11 5 13})
(def char-of {3 "|" 12 "-" 10 "F" 6 "7" 9 "L" 5 "J" 0 "."})

(defn parse-grid [path]
  (def lines (->> (slurp path) (string/split "\n") (map string/trim) (filter |(not (empty? $)))))
  (def rows (length lines))
  (def cols (length (first lines)))
  (def grid (array/new (* rows cols)))
  (each line lines
    (each b (string/bytes line)
      (array/push grid (mask-of b))))
  [rows cols grid])

(defn run-all [[rows cols m]]
  (def n (* rows cols))
  (def free (map |(not= $ -1) m))
  (def nfree (count identity free))

  (def e (array/new-filled (* 2 n) -1))
  (def ce (seq [_ :range [0 n]] @[]))

  (defn endpoints [id]
    (def a (div id 2))
    [a (+ a (if (even? id) 1 cols))])

  (for r 0 rows
    (for c 0 cols
      (def i (+ (* r cols) c))
      (when (free i)
        (when (and (< (+ c 1) cols) (free (+ i 1)))
          (put e (* 2 i) 0)
          (array/push (ce i) (* 2 i))
          (array/push (ce (+ i 1)) (* 2 i)))
        (when (and (< (+ r 1) rows) (free (+ i cols)))
          (put e (+ 1 (* 2 i)) 0)
          (array/push (ce i) (+ 1 (* 2 i)))
          (array/push (ce (+ i cols)) (+ 1 (* 2 i)))))))

  (def deg (array/new-filled n 0))
  (def other (seq [i :range [0 n]] i))
  (def state @[0]) # count of active edges
  (def trail @[])
  (def queue @[])
  (var bad false)
  (var cyc false)

  (defn tput [arr idx v]
    (array/push trail arr idx (arr idx))
    (put arr idx v))

  (defn undo [mark]
    (while (> (length trail) mark)
      (def old (array/pop trail))
      (def idx (array/pop trail))
      (put (array/pop trail) idx old)))

  (defn set-edge [id val]
    (def cur (e id))
    (cond
      (= cur val) nil
      (not= cur 0) (set bad true)
      (let [[a b] (endpoints id)]
        (tput e id val)
        (if (= val -1)
          (array/push queue a b)
          (if (or (>= (deg a) 2) (>= (deg b) 2))
            (set bad true)
            (let [oa (other a) ob (other b)
                  next-edges (+ 1 (state 0))]
              (if (and (= oa b) cyc (not= next-edges nfree))
                (set bad true)
                (do
                  (tput deg a (+ 1 (deg a)))
                  (tput deg b (+ 1 (deg b)))
                  (tput state 0 next-edges)
                  (when (not= oa b)
                    (tput other oa ob)
                    (tput other ob oa))
                  (array/push queue a b oa ob)))))))))

  (defn check-cell [i]
    (def es (ce i))
    (var on 0)
    (var un 0)
    (each id es (case (e id) 1 (++ on) 0 (++ un)))
    (cond
      (or (> on 2) (< (+ on un) 2)) (set bad true)
      (and (= on 2) (> un 0)) (each id es (when (= 0 (e id)) (set-edge id -1)))
      (and (< on 2) (= (+ on un) 2)) (each id es (when (= 0 (e id)) (set-edge id 1))))
    # Prune edges
    (when (and cyc (not bad) (= 1 (deg i)) (not= (+ 1 (state 0)) nfree))
      (def o (other i))
      (each id es
        (when (and (= 0 (e id)) (some |(= $ o) (endpoints id)))
          (set-edge id -1)))))

  (defn propagate []
    (while (and (not bad) (> (length queue) 0))
      (check-cell (array/pop queue)))
    (when bad (array/clear queue))
    (not bad))

  (defn cell-edges [i]
    (def r (div i cols))
    (def c (% i cols))
    [[1 (when (> r 0) (+ 1 (* 2 (- i cols))))]
     [2 (when (< (+ r 1) rows) (+ 1 (* 2 i)))]
     [4 (when (> c 0) (* 2 (- i 1)))]
     [8 (when (< (+ c 1) cols) (* 2 i))]])

  (defn mask-at [i]
    (var mk 0)
    (each [dir id] (cell-edges i)
      (when (and id (= 1 (e id))) (set mk (bor mk dir))))
    mk)

  (defn score []
    (sum (seq [i :range [0 n] :when (and (free i) (= 2 (deg i)))]
           (* (time-of (mask-at i)) (+ 1 (div i cols) (* 1000 (% i cols)))))))

  (defn connected? []
    (def start (find-index identity free))
    (def seen (array/new-filled n false))
    (def stack @[start])
    (put seen start true)
    (var cnt 0)
    (while (> (length stack) 0)
      (def i (array/pop stack))
      (++ cnt)
      (each id (ce i)
        (when (not= -1 (e id))
          (each j (endpoints id)
            (unless (seen j)
              (put seen j true)
              (array/push stack j))))))
    (= cnt nfree))

  (defn pick-edge []
    (var best nil)
    (var best-key 1000)
    (for i 0 n
      (when (and (free i) (< (deg i) 2))
        (def un (count |(= 0 (e $)) (ce i)))
        (def key (+ (* 2 un) (if (= 1 (deg i)) 0 1)))
        (when (< key best-key)
          (set best-key key)
          (set best i))))
    (when best (find |(= 0 (e $)) (ce best))))

  (defn search []
    (cond
      (= (state 0) nfree) true
      (not (connected?)) false
      (if-let [id (pick-edge)]
        (let [mark (length trail)]
          (set-edge id 1)
          (if (and (propagate) (search))
            true
            (do
              (undo mark)
              (set bad false)
              (array/clear queue)
              (set-edge id -1)
              (and (propagate) (search)))))
        false)))

  (for i 0 n
    (when (> (m i) 0)
      (each [dir id] (cell-edges i)
        (def want (not= 0 (band (m i) dir)))
        (if id
          (set-edge id (if want 1 -1))
          (when want (set bad true))))))
  (for i 0 n (when (free i) (array/push queue i)))

  (if (not (propagate))
    (print "Invalid initial grid")
    (do
      (printf "Part 1: %d" (score))
      (set cyc true)
      (for i 0 n (when (free i) (array/push queue i)))
      (if (and (propagate) (search))
        (do
          (printf "Part 2: %d" (score))
          (when (<= rows 12)
            (for r 0 rows
              (print (string/join
                       (seq [c :range [0 cols] :let [i (+ (* r cols) c)]]
                         (if (free i) (char-of (mask-at i)) "#")))))))
        (print "Part 2: No solution")))))

(defn main [& args] (run-all (parse-grid "input/day09.txt")))
