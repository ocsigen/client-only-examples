(* Formulas with one variable: a type, and functions that look at its cases *)

type t = X | Number of int | Sum of t * t | Product of t * t

let rec derivative = function
  | X -> Number 1
  | Number _ -> Number 0
  | Sum (a, b) -> Sum (derivative a, derivative b)
  | Product (a, b) -> Sum (Product (derivative a, b), Product (a, derivative b))

let rec simplify = function
  | (X | Number _) as e -> e
  | Sum (a, b) -> (
    match simplify a, simplify b with
    | Number 0, e | e, Number 0 -> e
    | Number a, Number b -> Number (a + b)
    | a, b -> Sum (a, b)
  )
  | Product (a, b) -> (
    match simplify a, simplify b with
    | Number 0, _ | _, Number 0 -> Number 0
    | Number 1, e | e, Number 1 -> e
    | Number a, Number b -> Number (a * b)
    | a, b -> Product (a, b)
  )

(* Modulo 4096, because the values of the formula below are very large *)
let rec value x = function
  | X -> x
  | Number n -> n
  | Sum (a, b) -> (value x a + value x b) land 4095
  | Product (a, b) -> value x a * value x b land 4095

(* x (x + 1) (x + 2) ... (x + 12) *)
let formula =
  List.fold_left
    (fun e n -> Product (e, Sum (X, Number n)))
    X
    (List.init 12 (( + ) 1))

let compute () =
  let next e = simplify (derivative e) in
  let third = next (next (next formula)) in
  List.init 500 (fun x -> value x third)
