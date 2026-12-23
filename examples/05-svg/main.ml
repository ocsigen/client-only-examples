(* SVG with the typed combinators of Tyxml: lengths, colours and transforms
   are checked by the type system. The clock shows 10:10. *)

open Js_of_ocaml_tyxml.Tyxml_js

let rotate angle = Svg.a_transform [`Rotate ((angle, None), None)]

(* A vertical line from [y1] to [y2], rotated by [angle] degrees around the
   centre of the clock. *)
let line ?(width = 1.) ?(color = "black") ~y1 ~y2 angle =
  Svg.(
    line
      ~a:
        [ a_x1 (0., None)
        ; a_y1 (y1, None)
        ; a_x2 (0., None)
        ; a_y2 (y2, None)
        ; a_stroke (`Color (color, None))
        ; a_stroke_width (width, None)
        ; rotate angle
        ]
      []
  )

let tick i = line ~y1:(-80.) ~y2:(-90.) (float_of_int i *. 30.)

let hand ~length ~width angle =
  line ~width ~color:"darkred" ~y1:0. ~y2:(-.length) angle

let clock =
  Html.svg
    ~a:
      Svg.
        [ a_width (200., None)
        ; a_height (200., None)
        ; a_viewBox (-100., -100., 200., 200.)
        ]
    Svg.(
      circle
        ~a:[a_r (95., None); a_fill `None; a_stroke (`Color ("black", None))]
        []
      :: hand ~length:50. ~width:4. 305.
      :: hand ~length:75. ~width:2. 60.
      :: List.init 12 tick
    )

let () = Register.body [clock]
