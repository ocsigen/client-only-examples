type computation = Picture | Formula

let computations = [Picture; Formula]

type t = {last : int; best : int; count : int}

let to_string {last; best; count} = Printf.sprintf "%d,%d,%d" last best count

let of_string s =
  match List.map int_of_string_opt (String.split_on_char ',' s) with
  | [Some last; Some best; Some count] -> Some {last; best; count}
  | _ -> None

let key engine computation =
  String.concat "."
    [ "time"
    ; Engine.to_string engine
    ; (match computation with Picture -> "picture" | Formula -> "formula")
    ]

let load key = Option.bind (Storage.get key) of_string

type cell = {key : string; time : t option React.S.t; set : t option -> unit}

let cells =
  let cell engine computation =
    let key = key engine computation in
    let time, set = React.S.create (load key) in
    (engine, computation), {key; time; set = (fun time -> set time)}
  in
  List.concat_map (fun engine -> List.map (cell engine) computations) Engine.all

(* Another tab has measured something *)
let () =
  Storage.on_change (fun () ->
      List.iter (fun (_, {key; set; _}) -> set (load key)) cells
  )

let get engine computation = (List.assoc (engine, computation) cells).time

let measure f =
  let start = Unix.gettimeofday () in
  let result = f () in
  result, Float.(to_int (round (1000. *. (Unix.gettimeofday () -. start))))

let record computation ms =
  let {key; time; set} = List.assoc (Engine.current, computation) cells in
  let new_time =
    match React.S.value time with
    | None -> {last = ms; best = ms; count = 1}
    | Some {best; count; _} -> {last = ms; best = min ms best; count = count + 1}
  in
  set (Some new_time);
  Storage.set key (to_string new_time)

let complete () =
  List.for_all (fun (_, {time; _}) -> React.S.value time <> None) cells

let forget () =
  List.iter (fun (_, {key; set; _}) -> set None; Storage.remove key) cells
