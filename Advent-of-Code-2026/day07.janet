(def peg
  ~{:main (split "\n" (* (? :ws) (+ :at :offset :between) (? :ws) -1))
    :ws (some (set " \t\r"))
    :name (<- :w+)
    :num (/ (<- (* (? (set "+-")) :d+)) ,scan-number)
    :at (/ (* :name " is at " :num "," :num) ,|[:at $0 $1 $2])
    :offset (/ (* :name " is " :num "," :num " from " :name) ,|[:offset $0 $1 $2 $3])
    :between (/ (* :name " is between " :name " and " :name) ,|[:between $0 $1 $2])})

(defn collect-names [rules]
  # "Return a list of every unique point name mentioned in rules."
  (def seen @{})
  (each r rules
    (match r
      [:at a _ _] (put seen a true)
      [:offset dst _ _ src] (do (put seen dst true) (put seen src true))
      [:between mid a b] (do (put seen mid true) (put seen a true) (put seen b true))))
  (keys seen))

(defn rule->row [rule name->col num-vars axis]
  # "Convert one spatial rule into an augmented matrix row [c0 ... c_{n-1} rhs]."
  (def row (array/new-filled (+ num-vars 1) 0))
  (def rhs-col num-vars)
  (match rule
    [:at name x y]
    (do
      (put row (in name->col name) 1)
      (put row rhs-col (if (= axis :x) x y)))

    [:offset dst dx dy src]
    (do
      (put row (name->col dst) 1)
      (put row (name->col src) -1)
      (put row rhs-col (if (= axis :x) dx dy)))

    [:between mid a b]
    (do
      (put row (name->col mid) 2)
      (put row (name->col a) -1)
      (put row (name->col b) -1)))
  row)

(defn swap-rows [rows i j]
  (when (not= i j)
    (def tmp (rows i))
    (put rows i (rows j))
    (put rows j tmp)))

(defn gauss-jordan! [rows num-vars]
  # "Reduce matrix rows in-place to simplify variable relationships."
  (def num-rows (length rows))
  (def rhs-col num-vars)
  (var pivot-row 0)

  (for col 0 num-vars
    # Find a non-zero pivot at or below pivot-row
    (var found nil)
    (for r pivot-row num-rows
      (when (not= (get-in rows [r col]) 0)
        (set found r)
        (break)))

    (when found (swap-rows rows pivot-row found)

      # Scale pivot row so the pivot entry becomes 1
      (def pivot-val (get-in rows [pivot-row col]))
      (for c col (+ rhs-col 1)
        (put-in rows [pivot-row c] (/ (get-in rows [pivot-row c]) pivot-val)))

      # Eliminate this column from all other rows
      (for r 0 num-rows
        (when (not= r pivot-row)
          (def factor (get-in rows [r col]))
          (when (not= factor 0)
            (for c col (+ rhs-col 1)
              (put-in rows [r c]
                      (- (get-in rows [r c])
                         (* factor (get-in rows [pivot-row c]))))))))

      (++ pivot-row))))

(defn extract-values [rows names]
  # "Collect values for variables isolated to a single non-zero term in a row."
  (def num-vars (length names))
  (def rhs-col num-vars)
  (def solved @{})

  (each row rows
    (var var-col nil)
    (var non-zero-count 0)
    (for c 0 num-vars
      (when (not= (row c) 0)
        (set var-col c)
        (++ non-zero-count)))
    (when (= non-zero-count 1)
      (put solved (names var-col) (/ (row rhs-col) (row var-col)))))

  solved)

(defn solve-axis [names rules axis]
  (def num-vars (length names))
  (def name->col (zipcoll names (range num-vars)))
  (def rows (map |(rule->row $ name->col num-vars axis) rules))
  (gauss-jordan! rows num-vars)
  (extract-values rows names))

(defn resolve-all [rules]
  (def names (collect-names rules))
  (def xs (solve-axis names rules :x))
  (def ys (solve-axis names rules :y))
  (def coords @{})
  (each name names
    (when (and (in xs name) (in ys name))
      (put coords name [(in xs name) (in ys name)])))
  coords)

(defn main [& args]
  (def coords
    (->> "input/day07.txt"
         (slurp)
         (string/trim)
         (peg/match peg)
         (resolve-all)))

  (each t ["SHOVEL" "X"]
    (def [x y] (coords t)) (printf "%s - %g,%g" t x y)))
