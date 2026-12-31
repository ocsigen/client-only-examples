(* A clock in SVG. Its hands follow a signal, updated every second. *)

open Js_of_ocaml
open Eliom.Content
open Lwt.Syntax

let seconds_of_day () =
  let now = new%js Js.date_now in
  (3600 * now##getHours) + (60 * now##getMinutes) + now##getSeconds

let rotate angle = [`Rotate ((angle, None), None)]

let line ~attributes ~from ~length =
  Svg.F.(
    line
      ~a:
        (a_x1 (0., None)
        :: a_x2 (0., None)
        :: a_y1 (-.from, None)
        :: a_y2 (-.(from +. length), None)
        :: attributes
        )
      []
  )

let clock () =
  let time, set_time = React.S.create (seconds_of_day ()) in
  (* It stops when the user goes to another page *)
  let rec tick () =
    set_time (seconds_of_day ());
    let* () = Js_of_ocaml_lwt.Lwt_js.sleep 1. in
    tick ()
  in
  Eliom.Client.Page_status.while_active tick;
  let hand name ~length ~period =
    let angle t = rotate (360. *. float (t mod period) /. float period) in
    line ~from:0. ~length
      ~attributes:Svg.[F.a_class [name]; R.a_transform (React.S.map angle time)]
  in
  let mark i =
    line ~from:82. ~length:8.
      ~attributes:Svg.F.[a_class ["mark"]; a_transform (rotate (30. *. float i))]
  in
  Html.F.svg
    ~a:Svg.F.[a_class ["clock"]; a_viewBox (-100., -100., 200., 200.)]
    (Svg.F.circle ~a:Svg.F.[a_class ["face"]; a_r (96., None)] []
     :: List.init 12 mark
    @ [ hand "hours" ~length:50. ~period:43200
      ; hand "minutes" ~length:72. ~period:3600
      ; hand "seconds" ~length:78. ~period:60
      ]
    )

let demo () = [clock ()]
