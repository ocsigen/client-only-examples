(* The budget of a party: everything is computed from signals. *)

open Js_of_ocaml
open Eliom.Content
open Html

type expense =
  {name : string; hue : int; amount : int React.S.t; set_amount : int -> unit}

(* The data. They live as long as the program, not only as the page. *)

let expenses, handle = ReactiveData.RList.create []

let add =
  let count = ref 0 in
  fun name amount ->
    let amount, set_amount = React.S.create amount in
    let hue = 210 + (75 * !count) in
    incr count;
    ReactiveData.RList.snoc {name; hue; amount; set_amount} handle

let () = add "Pizza" 120; add "DJ" 200; add "Cocktails" 80
let guests, set_guests = React.S.create 12

(* The amounts change, and the list too *)
let amounts =
  React.S.bind ~eq:( = )
    (* Not [=], which fails on the functions of the expenses *)
    (ReactiveData.RList.signal ~eq:( == ) expenses) (fun l ->
      React.S.merge ~eq:( = )
        (fun acc amount -> amount :: acc)
        []
        (List.rev_map (fun e -> React.S.map (fun n -> e.hue, n) e.amount) l)
  )

let total = React.S.map (List.fold_left (fun sum (_, n) -> sum + n) 0) amounts
let price = React.S.l2 (fun t n -> float t /. float n) total guests

(* The page. No code updates it. *)

let row e =
  let remove _ =
    ReactiveData.RList.remove
      (Option.get
         (List.find_index (( == ) e) (ReactiveData.RList.value expenses))
      )
      handle
  in
  F.li
    ~a:[F.a_style (Printf.sprintf "--row: %d" e.hue)]
    [ F.span [F.txt e.name]
    ; Slider.make ~label:e.name ~min:1 ~max:500 (React.S.value e.amount)
        e.set_amount
    ; F.span [R.txt (React.S.map (Printf.sprintf "%d €") e.amount)]
    ; F.button
        ~a:
          [ F.a_onclick remove
          ; F.a_aria "label" [[%i18n S.budget_remove ~name:e.name]]
          ]
        [F.txt "×"]
    ]

(* A slice of the chart, between two angles given in turns *)
let slice (hue, start, finish) =
  let point turn =
    let angle = 2. *. Float.pi *. turn in
    Printf.sprintf "%.3f,%.3f" (sin angle) (-.cos angle)
  in
  (* A full circle would start and stop at the same point *)
  let finish = min finish (start +. 0.9999) in
  let large = if finish -. start > 0.5 then 1 else 0 in
  Svg.F.path
    ~a:
      Svg.F.
        [ a_style (Printf.sprintf "--row: %d" hue)
        ; a_d
            (Printf.sprintf "M0,0 L%s A1,1 0 %d 1 %s Z" (point start) large
               (point finish)
            )
        ]
    []

let slices =
  let add_slice total (start, l) (hue, n) =
    let stop = start +. (float n /. float total) in
    stop, (hue, start, stop) :: l
  in
  React.S.l2
    (fun total l -> List.rev (snd (List.fold_left (add_slice total) (0., []) l)))
    total amounts

let chart () =
  F.svg
    ~a:Svg.F.[a_class ["chart"]; a_viewBox (-1.05, -1.05, 2.1, 2.1)]
    [ Svg.F.title (Svg.F.txt [%i18n S.budget_chart])
    ; Svg.R.g
        (ReactiveData.RList.map slice (ReactiveData.RList.from_signal slices))
    ]

let demo ~success () =
  let name =
    D.Raw.input
      ~a:
        [ D.a_placeholder [%i18n S.budget_new]
        ; D.a_required ()
        ; D.a_aria "label" [[%i18n S.budget_new]]
        ]
      ()
  in
  let submit ev =
    Dom.preventDefault ev;
    let input = To_dom.of_input name in
    let name = String.trim (Js.to_string input##.value) in
    if name <> ""
    then (
      add name 50;
      input##.value := Js.string "";
      success ()
    )
  in
  let each guests price =
    [%i18n S.budget_each ~guests ~several:(guests > 1) ~price]
  in
  [ F.div
      ~a:[F.a_class ["budget"]]
      [ chart ()
      ; F.div
          [ F.p
              ~a:[F.a_class ["total"]]
              [R.txt (React.S.map (fun n -> [%i18n S.budget_total ~n]) total)]
          ; F.p [R.txt (React.S.l2 each guests price)]
          ; Slider.make ~label:[%i18n S.budget_guests] ~min:1 ~max:50
              (React.S.value guests) set_guests
          ]
      ]
  ; R.ul ~a:[F.a_class ["expenses"]] (ReactiveData.RList.map row expenses)
  ; F.Raw.form
      ~a:[F.a_onsubmit submit]
      [name; F.button [F.txt [%i18n S.budget_add]]]
  ]
