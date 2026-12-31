(* A flower in SVG: twelve times the same petal, turned a little more. *)

open Eliom.Content

let petals = 12

let petal i =
  let angle = 360. *. float i /. float petals in
  let color = Printf.sprintf "hsl(%.0f, 75%%, 60%%)" angle in
  Svg.F.(
    ellipse
      ~a:
        [ a_cy (-55., None)
        ; a_rx (15., None)
        ; a_ry (40., None)
        ; a_fill (`Color (color, None))
        ; a_transform [`Rotate ((angle, None), None)]
        ]
      []
  )

let flower () =
  Html.F.svg
    ~a:Svg.F.[a_class ["flower"]; a_viewBox (-100., -100., 200., 200.)]
    (List.init petals petal @ [Svg.F.circle ~a:[Svg.F.a_r (18., None)] []])

let demo () = [flower ()]
