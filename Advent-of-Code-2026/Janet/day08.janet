let fib n =
  let rec loop n a b acc =
    if n == 0 then List.rev acc else loop (n - 1) b (a + b) (a :: acc)
  in
  loop n 0 1 []

let rec iter lst fn =
  match lst with
  | [] -> ()
  | x :: xs ->
      let _ = fn x in
      iter xs fn

let mp lst fn = List.fold_left (fun acc x -> acc + fn x) 0 lst

let rec range_to s e = if s > e then [] else s :: range_to (s + 1) e

let print_list lst =
  Printf.printf "[";
  let rec loop lst =
    match lst with
    | [] -> print_endline "]\n"
    | [ x ] -> Printf.printf "%d]\n" x
    | x :: xs ->
        Printf.printf "%d, " x;
        loop xs
  in
  loop lst

let () =
  print_list @@ fib 10;
  print_int @@ mp (range_to 1 10) (fun x -> x)
