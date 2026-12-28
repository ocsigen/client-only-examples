(* The same two computations, with the two compiled versions *)

open Eliom.Content.Html

let measure ~success _ =
  let run computation f =
    let result, ms = Times.measure f in
    (* The compiler must not remove a computation without effect *)
    ignore (Sys.opaque_identity result);
    Times.record computation ms
  in
  run Picture (fun () -> Mandelbrot.(compute first_view));
  run Formula Formula.compute;
  if Times.complete () then success ()

let cell computation engine =
  let time = Times.get engine computation in
  let last = function
    | None -> [%i18n S.engine_none]
    | Some {Times.last; _} -> [%i18n S.engine_ms ~ms:last]
  in
  let best = function
    | None -> ""
    | Some {Times.best; count; _} -> [%i18n S.engine_best ~n:count ~ms:best]
  in
  F.td
    [ R.txt (React.S.map last time)
    ; F.br ()
    ; F.small [R.txt (React.S.map best time)]
    ]

let table () =
  let version engine =
    let now = if engine = Engine.current then [%i18n S.engine_now] else "" in
    F.th [F.txt (Engine.name engine); F.br (); F.small [F.txt now]]
  in
  let line name computation =
    F.tr (F.th [F.txt name] :: List.map (cell computation) Engine.all)
  in
  F.table
    ~thead:(F.thead [F.tr (F.td [] :: List.map version Engine.all)])
    [ line [%i18n S.engine_picture] Picture
    ; line [%i18n S.engine_formula] Formula
    ]

let demo ~success () =
  let other = List.find (( <> ) Engine.current) Engine.all in
  let switch_attributes = if Engine.can_switch then [] else [F.a_disabled ()] in
  [ table ()
  ; F.div
      ~a:[F.a_class ["row"]]
      [ F.button
          ~a:[F.a_class ["big"]; F.a_onclick (measure ~success)]
          [F.txt [%i18n S.engine_measure]]
      ; F.button
          ~a:(F.a_onclick (fun _ -> Engine.switch ()) :: switch_attributes)
          [F.txt [%i18n S.engine_switch ~engine:(Engine.name other)]]
      ]
  ; F.p ~a:[F.a_class ["note"]] [F.txt [%i18n S.engine_help]]
  ]
