(def inf math/inf)
(def dot (chr "."))
(def N 0)
(def E 1)
(def S 2)
(def W 3)
(def dirs [[1 0] [-1 0] [0 1] [0 -1]])

(def room-peg
  ~{:nl (+ "\r\n" "\n")
    :blanks (any (set "\r\n"))
    :line (<- (some (if-not (set "\r\n") 1)))
    :block (group (some (* :line (+ :nl (not 1)))))
    :room (group (* "Room \"" (<- 1) "\":" :blanks :block :blanks :block))
    :main (any (+ :room 1))})

(defn parse-rooms [text]
  (tabseq [[name diagram mundane] :in (peg/match room-peg text)]
    name {:diagram diagram :mundane mundane}))

(defn room-matrix [m]
  (def n (length m))
  (def mid (brshift n 1))
  (def doors [[0 mid] [mid (dec n)] [(dec n) mid] [mid 0]])
  (defn bfs [start]
    (def dist @{start 0})
    (def q @[start])
    (var head 0)
    (while (< head (length q))
      (def [r c] (q head))
      (++ head)
      (loop [[dr dc] :in dirs
             :let [nr (+ r dr) nc (+ c dc)]
             :when (and (>= nr 0) (< nr n) (>= nc 0) (< nc n)
                        (= dot (get (m nr) nc))
                        (nil? (dist [nr nc])))]
        (put dist [nr nc] (inc (dist [r c])))
        (array/push q [nr nc])))
    dist)
  (seq [p :range [0 4]
        q :range [0 4]
        :let [d (bfs (doors p))]]
    (get d (doors q) inf)))

(defn shortest [adj src]
  (def dist (array/new-filled (length adj) inf))
  (put dist src 0)
  (def q @[src])
  (var head 0)
  (while (< head (length q))
    (def u (q head))
    (++ head)
    (loop [[v w] :in (adj u)
           :let [nd (+ (dist u) w)]
           :when (< nd (dist v))]
      (put dist v nd)
      (array/push q v)))
  dist)

(defn compose [diagram mats]
  (def g (length diagram))
  (defn id [r c p] (-> r (* g) (+ c) (* 4) (+ p)))
  (def adj (seq [_ :range [0 (* g g 4)]] @[]))
  (loop [r :range [0 g]
         c :range [0 g]
         p :range [0 4]
         q :range [0 4]
         :let [m (mats (string/from-bytes (get (diagram r) c)))
               w (m (-> p (* 4) (+ q)))]
         :when (and (not= p q) (< w inf))]
    (array/push (adj (id r c p)) [(id r c q) w]))
  (loop [r :range [0 g]
         c :range [0 g]
         [dr dc pa pb] :in [[0 1 E W] [1 0 S N]]
         :let [r2 (+ r dr) c2 (+ c dc)
               a (id r c pa) b (id r2 c2 pb)]
         :when (and (< r2 g) (< c2 g))]
    (array/push (adj a) [b 1])
    (array/push (adj b) [a 1]))
  (def mid (brshift g 1))
  (def ports [(id 0 mid N) (id mid (dec g) E) (id (dec g) mid S) (id mid 0 W)])
  (seq [a :in ports
        b :in ports
        :let [d (shortest adj a)]]
    (d b)))

(defn solve [rooms expansions]
  (var mats (tabseq [[name r] :pairs rooms] name (room-matrix (r :mundane))))
  (repeat (inc expansions)
    (set mats (tabseq [[name r] :pairs rooms] name (compose (r :diagram) mats))))
  ((mats "T") (-> W (* 4) (+ E))))

(defn main [&]
  (def rooms (parse-rooms (slurp "input/day12.txt")))
  (print "Day 12: " (solve rooms 8)))
