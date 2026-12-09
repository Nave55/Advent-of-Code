import gleam/deque
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set
import gleam/string
import simplifile

pub type LI =
  List(Int)

pub type LLI =
  List(LI)

pub type Data {
  Data(indicator: Int, target: LI, buttons: LLI)
}

pub type LB =
  List(Bool)

pub type Rat =
  #(Int, Int)

pub type LR =
  List(Rat)

pub type LLR =
  List(LR)

pub type TII =
  #(Int, Int, Int)

pub fn main() {
  let con = parse_input("input/day10.txt")
  let pt1 = solution1(con) |> int.to_string
  case solution2(con) {
    Ok(#(pt2_total, _)) ->
      io.println("Part 1: " <> pt1 <> "\nPart 2: " <> int.to_string(pt2_total))
    Error(bad_data) ->
      io.println(
        "Part 1: " <> pt1 <> "\nPart 2 failed on: " <> string.inspect(bad_data),
      )
  }
}

fn bits_to_int(bits: List(Int)) -> Int {
  list.fold(bits, 0, fn(acc, bit) { acc * 2 + bit })
}

fn button_to_mask(indices: List(Int), width: Int) -> Int {
  list.fold(indices, 0, fn(acc, i) {
    let shift = width - 1 - i
    case shift >= 0 {
      True -> int.bitwise_or(acc, int.bitwise_shift_left(1, shift))
      False -> acc
    }
  })
}

fn parse_int_list(s: String) -> List(Int) {
  let len = string.length(s)
  case len > 2 {
    True ->
      s
      |> string.slice(1, len - 2)
      |> string.split(",")
      |> list.filter_map(fn(part) { int.parse(string.trim(part)) })
    False -> []
  }
}

fn parse_indicator(s: String) -> Int {
  let len = string.length(s)
  let inner = case len > 2 {
    True -> string.slice(s, 1, len - 2)
    False -> ""
  }
  inner
  |> string.to_graphemes
  |> list.map(fn(ch) {
    case ch {
      "." -> 0
      _ -> 1
    }
  })
  |> bits_to_int
}

fn parse_input(path: String) -> List(Data) {
  let assert Ok(con) = simplifile.read(path)

  con
  |> string.replace("\r\n", "\n")
  |> string.trim_end
  |> string.split("\n")
  |> list.filter(fn(line) { string.trim(line) != "" })
  |> list.map(fn(line) {
    let assert Ok(#(indicator_str, rest)) = string.split_once(line, " ")
    let parts =
      string.split(rest, " ")
      |> list.filter(fn(p) { p != "" })
    let assert Ok(volt_str) = list.last(parts)
    let button_strs = list.take(parts, list.length(parts) - 1)
    let indicator = parse_indicator(indicator_str)
    let buttons = list.map(button_strs, parse_int_list)
    let voltage = parse_int_list(volt_str)

    Data(indicator: indicator, target: voltage, buttons: buttons)
  })
}

fn bfs_xor(
  queue: deque.Deque(#(Int, Int)),
  visited: set.Set(Int),
  masks: List(Int),
  target: Int,
) -> Result(Int, Nil) {
  case deque.pop_front(queue) {
    Error(_) -> Error(Nil)
    Ok(#(#(state, steps), rest)) -> {
      let next_steps = steps + 1
      let #(next_q, next_vis, found) =
        list.fold(masks, #(rest, visited, False), fn(acc, mask) {
          let #(q, vis, done) = acc
          case done {
            True -> acc
            False -> {
              let next_state = int.bitwise_exclusive_or(state, mask)
              case next_state == target {
                True -> #(q, vis, True)
                False ->
                  case set.contains(vis, next_state) {
                    True -> acc
                    False -> #(
                      deque.push_back(q, #(next_state, next_steps)),
                      set.insert(vis, next_state),
                      False,
                    )
                  }
              }
            }
          }
        })

      case found {
        True -> Ok(next_steps)
        False -> bfs_xor(next_q, next_vis, masks, target)
      }
    }
  }
}

fn press_buttons_part1(data: Data) -> Result(Int, Nil) {
  let width = list.length(data.target)
  let masks = list.map(data.buttons, button_to_mask(_, width))

  case data.indicator == 0 {
    True -> Ok(0)
    False ->
      bfs_xor(
        deque.from_list([#(0, 0)]),
        set.from_list([0]),
        masks,
        data.indicator,
      )
  }
}

fn solution1(lst: List(Data)) -> Int {
  use acc, x <- list.fold(lst, 0)
  case press_buttons_part1(x) {
    Ok(val) -> acc + val
    Error(_) -> acc
  }
}

// -------------- Part 2 -------------------

fn gcd(a: Int, b: Int) -> Int {
  let a = int.absolute_value(a)
  let b = int.absolute_value(b)
  case b == 0 {
    True -> a
    False -> gcd(b, a % b)
  }
}

fn lcm(a: Int, b: Int) -> Int {
  case a == 0 || b == 0 {
    True -> 0
    False -> int.absolute_value(a * b) / gcd(a, b)
  }
}

fn free_indices(flags: LB) -> LI {
  list.index_fold(flags, [], fn(acc, b, i) {
    case b {
      True -> [i, ..acc]
      False -> acc
    }
  })
  |> list.reverse
}

fn normalize_rat(r: Rat) -> Rat {
  let #(n, d) = r
  case d == 0 {
    True -> #(0, 1)
    False -> {
      let g = gcd(n, d)
      let sign = case d < 0 {
        True -> -1
        False -> 1
      }
      #(sign * { n / g }, int.absolute_value(d / g))
    }
  }
}

fn rat_from_int(i: Int) -> Rat {
  normalize_rat(#(i, 1))
}

fn rat_zero() -> Rat {
  #(0, 1)
}

fn rat_add(a: Rat, b: Rat) -> Rat {
  let #(an, ad) = a
  let #(bn, bd) = b
  normalize_rat(#(an * bd + bn * ad, ad * bd))
}

fn rat_sub(a: Rat, b: Rat) -> Rat {
  let #(an, ad) = a
  let #(bn, bd) = b
  normalize_rat(#(an * bd - bn * ad, ad * bd))
}

fn rat_mul(a: Rat, b: Rat) -> Rat {
  let #(an, ad) = a
  let #(bn, bd) = b
  normalize_rat(#(an * bn, ad * bd))
}

fn rat_div(a: Rat, b: Rat) -> Rat {
  let #(an, ad) = a
  let #(bn, bd) = b
  case bn == 0 {
    True -> #(0, 1)
    False -> normalize_rat(#(an * bd, ad * bn))
  }
}

fn rat_is_zero(a: Rat) -> Bool {
  a.0 == 0
}

fn rat_is_integer(a: Rat) -> Bool {
  let #(n, d) = a
  d != 0 && n % d == 0
}

fn rat_to_int(a: Rat) -> Int {
  let #(n, d) = a
  n / d
}

fn nth_or(xs: List(a), i: Int, default: a) -> a {
  case i < 0 {
    True -> default
    False ->
      case list.drop(xs, i) {
        [] -> default
        [x, ..] -> x
      }
  }
}

fn replace_elem(xs: List(a), i: Int, v: a) -> List(a) {
  list.index_map(xs, fn(x, idx) {
    case idx == i {
      True -> v
      False -> x
    }
  })
}

fn replace_row_rat(matrix: LLR, r: Int, row: LR) -> LLR {
  replace_elem(matrix, r, row)
}

fn build_matrix_rat(target: LI, buttons: LLI) -> LLR {
  let height = list.length(target)
  let width = list.length(buttons) + 1
  let zeros_row = list.repeat(rat_zero(), width)
  let init_mat = list.repeat(zeros_row, height)

  let with_cols =
    list.index_map(buttons, fn(col, ind) {
      list.map(col, fn(row_i) { #(row_i, ind) })
    })
    |> list.flatten
    |> list.fold(init_mat, fn(m, pair) {
      let #(row_i, col_j) = pair
      let row = nth_or(m, row_i, zeros_row)
      let new_row = replace_elem(row, col_j, rat_from_int(1))
      replace_row_rat(m, row_i, new_row)
    })

  list.index_map(with_cols, fn(row, i) {
    replace_elem(row, width - 1, rat_from_int(nth_or(target, i, 0)))
  })
}

fn leading_col_rat(row: LR) -> Int {
  let width = list.length(row)
  list.range(0, width - 2)
  |> list.fold(-1, fn(acc, j) {
    case acc {
      -1 ->
        case !rat_is_zero(nth_or(row, j, rat_zero())) {
          True -> j
          False -> -1
        }
      _ -> acc
    }
  })
}

fn normalize_pivot_row(mat: LLR, row: Int, col: Int) -> LLR {
  let row_r = nth_or(mat, row, [])
  let pivot = nth_or(row_r, col, rat_zero())
  case rat_is_zero(pivot) {
    True -> mat
    False -> {
      let norm_row = list.map(row_r, fn(v) { rat_div(v, pivot) })
      replace_row_rat(mat, row, norm_row)
    }
  }
}

fn reduce_row_rat(
  mat: LLR,
  height: Int,
  width: Int,
  row: Int,
  col: Int,
) -> LLR {
  let mat1 = normalize_pivot_row(mat, row, col)
  let norm_row = nth_or(mat1, row, [])
  list.index_map(list.range(0, height - 1), fn(_, i) {
    case i == row {
      True -> norm_row
      False -> {
        let row_i = nth_or(mat1, i, [])
        let factor = nth_or(row_i, col, rat_zero())
        list.map(list.range(0, width - 1), fn(j) {
          rat_sub(
            nth_or(row_i, j, rat_zero()),
            rat_mul(factor, nth_or(norm_row, j, rat_zero())),
          )
        })
      }
    }
  })
}

fn zero_row_rat(row: LR, width: Int) -> Bool {
  list.range(0, width - 2)
  |> list.all(fn(j) { rat_is_zero(nth_or(row, j, rat_zero())) })
}

fn remove_zero_rows_rat(matrix: LLR, width: Int) -> LLR {
  list.filter(matrix, fn(row) { !zero_row_rat(row, width) })
}

fn row_max_rat(matrix: LLR, start_row: Int, col: Int, height: Int) -> Int {
  list.range(start_row, height - 1)
  |> list.fold(#(-1, rat_zero()), fn(acc, i) {
    let val = nth_or(nth_or(matrix, i, []), col, rat_zero())
    case acc {
      #(_, bv) ->
        case rat_is_zero(bv) && !rat_is_zero(val) {
          True -> #(i, val)
          False -> acc
        }
    }
  })
  |> fn(x) { x.0 }
}

fn gauss_loop_rat(
  m: LLR,
  f: LB,
  row: Int,
  col: Int,
  free: Int,
  height: Int,
  width: Int,
) -> #(LLR, LB, Int, Int) {
  case row < height && col < width - 1 {
    True -> {
      let rm = row_max_rat(m, row, col, height)
      case rm < 0 {
        True ->
          gauss_loop_rat(
            m,
            replace_elem(f, col, True),
            row,
            col + 1,
            free + 1,
            height,
            width,
          )
        False -> {
          let swapped =
            replace_row_rat(
              replace_row_rat(m, row, nth_or(m, rm, [])),
              rm,
              nth_or(m, row, []),
            )
          let reduced = reduce_row_rat(swapped, height, width, row, col)
          gauss_loop_rat(reduced, f, row + 1, col + 1, free, height, width)
        }
      }
    }
    False -> #(m, f, free, col)
  }
}

fn gauss_eliminate_rat(
  matrix: LLR,
  free_cols: LB,
  height: Int,
  width: Int,
) -> #(LLR, LB, Int) {
  let #(m1, f1, _, col_after) =
    gauss_loop_rat(matrix, free_cols, 0, 0, 0, height, width)
  let f2 =
    list.range(col_after, width - 2)
    |> list.fold(f1, fn(f, j) { replace_elem(f, j, True) })
  let free_count2 =
    list.fold(f2, 0, fn(acc, b) {
      case b {
        True -> acc + 1
        False -> acc
      }
    })
  let m2 = remove_zero_rows_rat(m1, width)
  #(m2, f2, free_count2)
}

fn reduced_form_rat(target: LI, buttons: LLI) -> #(LLR, LB) {
  let mat0 = build_matrix_rat(target, buttons)
  let height = list.length(target)
  let width = list.length(buttons) + 1
  let free0 = list.repeat(False, width - 1)
  let #(mat, free_cols, _free_count) =
    gauss_eliminate_rat(mat0, free0, height, width)
  #(mat, free_cols)
}

fn find_lead_rows(mat: LLR) -> List(#(Int, Int)) {
  list.index_map(mat, fn(row, r) {
    let lc = leading_col_rat(row)
    case lc {
      -1 -> []
      _ -> [#(lc, r)]
    }
  })
  |> list.flatten
}

fn row_for_col(lead_rows: List(#(Int, Int)), col: Int) -> Int {
  case list.find(lead_rows, fn(pair) { pair.0 == col }) {
    Ok(#(_, r)) -> r
    Error(_) -> -1
  }
}

fn compute_presses_from_rat(
  mat: LLR,
  free_cols: LB,
  vars: LI,
) -> Result(LI, String) {
  let height = list.length(mat)
  let width = case height == 0 {
    True -> 0
    False -> list.length(nth_or(mat, 0, []))
  }
  let num_buttons = width - 1
  let free_ixs = free_indices(free_cols)
  let lead_rows = find_lead_rows(mat)

  let presses_res =
    list.range(0, num_buttons - 1)
    |> list.map(fn(col) {
      case nth_or(free_cols, col, False) {
        True -> {
          let free_pos_opt =
            list.index_fold(free_ixs, None, fn(acc, fcol, idx) {
              case acc {
                Some(_) -> acc
                None ->
                  case fcol == col {
                    True -> Some(idx)
                    False -> None
                  }
              }
            })
          case free_pos_opt {
            Some(pos) -> Ok(nth_or(vars, pos, 0))
            None ->
              Error(
                "free column index not found for col " <> int.to_string(col),
              )
          }
        }
        False -> {
          let r = row_for_col(lead_rows, col)
          case r {
            -1 -> Ok(0)
            _ -> {
              let row = nth_or(mat, r, [])
              let rhs = nth_or(row, width - 1, rat_zero())
              let sub =
                list.index_map(free_ixs, fn(fcol, k) {
                  let a = nth_or(row, fcol, rat_zero())
                  let x = rat_from_int(nth_or(vars, k, 0))
                  rat_mul(a, x)
                })
                |> list.fold(rat_zero(), rat_add)

              let val_rat = rat_sub(rhs, sub)
              let coeff = nth_or(row, col, rat_from_int(1))

              case rat_is_zero(coeff) {
                True ->
                  Error(
                    "zero pivot coefficient for column " <> int.to_string(col),
                  )
                False -> {
                  let solved = rat_div(val_rat, coeff)
                  case rat_is_integer(solved) {
                    True -> Ok(rat_to_int(solved))
                    False -> {
                      let #(n, d) = solved
                      Error(
                        "non-integer dependent variable at col "
                        <> int.to_string(col)
                        <> ": "
                        <> int.to_string(n)
                        <> "/"
                        <> int.to_string(d),
                      )
                    }
                  }
                }
              }
            }
          }
        }
      }
    })

  result.all(presses_res)
}

fn button_upper_bound(button_rows: LI, target: LI) -> Int {
  case button_rows {
    [] -> 0
    _ ->
      list.fold(button_rows, None, fn(acc, r) {
        let t = nth_or(target, r, 0)
        let bound = int.max(0, t)
        case acc {
          None -> Some(bound)
          Some(curr) -> Some(int.min(curr, bound))
        }
      })
      |> option.unwrap(0)
  }
}

fn compute_free_bounds(
  free_ixs: LI,
  buttons: LLI,
  target: LI,
) -> List(#(Int, Int)) {
  list.map(free_ixs, fn(fcol) {
    let b_rows = nth_or(buttons, fcol, [])
    #(0, button_upper_bound(b_rows, target))
  })
}

fn build_congruences(
  mat: LLR,
  free_ixs: LI,
) -> List(#(Int, List(#(Int, Int)), Int)) {
  let height = list.length(mat)
  let width = case height == 0 {
    True -> 0
    False -> list.length(nth_or(mat, 0, []))
  }

  list.map(mat, fn(row) {
    let denoms =
      list.map(free_ixs, fn(fcol) { nth_or(row, fcol, rat_zero()).1 })
      |> list.append([nth_or(row, width - 1, rat_zero()).1])

    let modulus =
      list.fold(denoms, 1, fn(acc, d) {
        case d == 0 {
          True -> acc
          False -> lcm(acc, int.absolute_value(d))
        }
      })

    case modulus <= 1 {
      True -> #(0, [], 0)
      False -> {
        let coeffs =
          list.index_map(free_ixs, fn(fcol, k) {
            let #(an, ad) = nth_or(row, fcol, rat_zero())
            let coeff = an * { modulus / ad }
            let coeff_modulus = { { coeff % modulus } + modulus } % modulus
            #(k, coeff_modulus)
          })

        let #(rn, rd) = nth_or(row, width - 1, rat_zero())
        let rhs_int = rn * { modulus / rd }
        let rhs_modulus = { { rhs_int % modulus } + modulus } % modulus

        #(modulus, coeffs, rhs_modulus)
      }
    }
  })
  |> list.filter(fn(c) {
    case c {
      #(0, _, _) -> False
      #(_modulus, coeffs, rhs_modulus) -> {
        let any_nonzero = list.any(coeffs, fn(p) { p.1 != 0 })
        any_nonzero || rhs_modulus != 0
      }
    }
  })
}

fn build_cong_index(
  congrs: List(#(Int, List(#(Int, Int)), Int)),
  free_count: Int,
) -> #(List(TII), List(List(#(Int, Int)))) {
  let congs_meta = list.map(congrs, fn(c) { #(c.0, c.2, list.length(c.1)) })

  let congs_by_var_init = list.repeat([], free_count)

  let pairs =
    list.index_map(congrs, fn(c, cong_idx) {
      list.map(c.1, fn(p) {
        let #(var_idx, coeff_mod) = p
        #(var_idx, #(cong_idx, coeff_mod))
      })
    })
    |> list.flatten

  let congs_by_var =
    list.fold(pairs, congs_by_var_init, fn(acc, pair) {
      let #(var_idx, cong_pair) = pair
      replace_elem(
        acc,
        var_idx,
        list.append(nth_or(acc, var_idx, []), [cong_pair]),
      )
    })

  #(congs_meta, congs_by_var)
}

fn update_congruences(
  val: Int,
  var_idx: Int,
  congs_meta: List(TII),
  congs_by_var: List(List(#(Int, Int))),
  sums: LI,
  counts: LI,
) -> #(LI, LI, Bool) {
  let related = nth_or(congs_by_var, var_idx, [])

  list.fold(related, #(sums, counts, False), fn(acc, pair) {
    let #(sums_acc, counts_acc, fail_acc) = acc
    case fail_acc {
      True -> acc
      False -> {
        let #(cong_idx, coeff) = pair
        let #(modulus, rhs, num_coeffs) =
          nth_or(congs_meta, cong_idx, #(1, 0, 0))

        let new_sum =
          { nth_or(sums_acc, cong_idx, 0) + coeff * { val % modulus } }
          % modulus
        let new_count = nth_or(counts_acc, cong_idx, 0) + 1
        let fail_now = new_count == num_coeffs && new_sum != rhs

        #(
          replace_elem(sums_acc, cong_idx, new_sum),
          replace_elem(counts_acc, cong_idx, new_count),
          fail_now,
        )
      }
    }
  })
}

fn row_sums_int(buttons: LLI, presses: LI, height: Int) -> LI {
  list.range(0, height - 1)
  |> list.map(fn(r) {
    list.index_map(buttons, fn(brows, j) {
      case list.contains(brows, r) {
        True -> nth_or(presses, j, 0)
        False -> 0
      }
    })
    |> list.fold(0, fn(acc, x) { acc + x })
  })
}

fn verify_solution(
  buttons: LLI,
  target: LI,
  presses: LI,
  prnt: Bool,
  number: a,
) -> Bool {
  let height = list.length(target)
  let sums = row_sums_int(buttons, presses, height)
  let diffs = list.index_map(sums, fn(s, i) { s - nth_or(target, i, 0) })
  let ok = list.all(diffs, fn(d) { d == 0 })
  case prnt {
    True -> {
      let sums_str = list.map(sums, int.to_string) |> string.join(", ")
      let targ_str = list.map(target, int.to_string) |> string.join(", ")
      io.println("Line " <> string.inspect(number))
      io.println("  presses:  " <> string.inspect(presses))
      io.println("  computed: [" <> sums_str <> "]")
      io.println("  target:   [" <> targ_str <> "]")
      io.println("  diffs:    " <> string.inspect(diffs))
      io.println("  valid:    " <> string.inspect(ok) <> "\n")
      ok
    }
    False -> ok
  }
}

fn dfs_incremental(
  idx: Int,
  free_count: Int,
  ranges: LLI,
  vars: LI,
  sums: LI,
  counts: LI,
  congs_meta: List(TII),
  congs_by_var: List(List(#(Int, Int))),
  mat: LLR,
  free_cols: LB,
  buttons: LLI,
  target: LI,
  best: Option(#(LI, Int)),
  num: Int,
) -> Option(#(LI, Int)) {
  case idx == free_count {
    True -> {
      case compute_presses_from_rat(mat, free_cols, vars) {
        Ok(presses) -> {
          let non_neg = list.all(presses, fn(x) { x >= 0 })
          case
            non_neg && verify_solution(buttons, target, presses, False, num)
          {
            True -> {
              let total = list.fold(presses, 0, fn(acc, x) { acc + x })
              case best {
                Some(#(_, bs)) if total >= bs -> best
                _ -> Some(#(presses, total))
              }
            }
            False -> best
          }
        }
        Error(_) -> best
      }
    }
    False -> {
      list.fold(nth_or(ranges, idx, []), best, fn(best_acc, val) {
        let new_vars = replace_elem(vars, idx, val)
        let #(new_sums, new_counts, fail) =
          update_congruences(val, idx, congs_meta, congs_by_var, sums, counts)
        case fail {
          True -> best_acc
          False ->
            dfs_incremental(
              idx + 1,
              free_count,
              ranges,
              new_vars,
              new_sums,
              new_counts,
              congs_meta,
              congs_by_var,
              mat,
              free_cols,
              buttons,
              target,
              best_acc,
              num,
            )
        }
      })
    }
  }
}

fn enumerate_feasible_incremental(
  mat: LLR,
  free_cols: LB,
  buttons: LLI,
  target: LI,
  num: Int,
) -> LI {
  let free_ixs = free_indices(free_cols)
  case free_ixs {
    [] -> {
      case compute_presses_from_rat(mat, free_cols, []) {
        Ok(p) -> p
        Error(_) -> list.repeat(0, list.length(free_cols))
      }
    }
    _ -> {
      let bounds = compute_free_bounds(free_ixs, buttons, target)
      let ranges = list.map(bounds, fn(b) { list.range(b.0, b.1) })
      let congrs = build_congruences(mat, free_ixs)
      let #(congs_meta, congs_by_var) =
        build_cong_index(congrs, list.length(free_ixs))
      let vars_init = list.repeat(0, list.length(free_ixs))
      let sums_init = list.repeat(0, list.length(congs_meta))
      let counts_init = list.repeat(0, list.length(congs_meta))

      case
        dfs_incremental(
          0,
          list.length(free_ixs),
          ranges,
          vars_init,
          sums_init,
          counts_init,
          congs_meta,
          congs_by_var,
          mat,
          free_cols,
          buttons,
          target,
          None,
          num,
        )
      {
        Some(#(presses, _)) -> presses
        None -> list.repeat(0, list.length(free_cols))
      }
    }
  }
}

pub fn solution2(lst: List(Data)) -> Result(#(Int, Int), Data) {
  list.try_fold(lst, #(0, 0), fn(acc, n) {
    let #(ttl, ind) = acc
    let #(re, free) = reduced_form_rat(n.target, n.buttons)
    let sol = enumerate_feasible_incremental(re, free, n.buttons, n.target, ind)
    let total = list.fold(sol, 0, fn(s_acc, x) { s_acc + x })
    case verify_solution(n.buttons, n.target, sol, True, ind) {
      True -> Ok(#(ttl + total, ind + 1))
      False -> Error(n)
    }
  })
}
