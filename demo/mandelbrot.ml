(* The Mandelbrot set: only computations on floating-point numbers. *)

open Js_of_ocaml
open Eliom.Content.Html

let width, height, steps = 480, 320, 1000

type view = {x : float; y : float; pixel : float}

let first_view = {x = -0.6; y = 0.; pixel = 0.0068}

(* How long does the point take to escape? *)
let escape_time cx cy =
  let rec loop x y n =
    let x2 = x *. x and y2 = y *. y in
    if n = steps || x2 +. y2 > 4.
    then n
    else loop (x2 -. y2 +. cx) ((2. *. x *. y) +. cy) (n + 1)
  in
  loop 0. 0. 0

let position view i j =
  ( view.x +. (float (i - (width / 2)) *. view.pixel)
  , view.y +. (float (j - (height / 2)) *. view.pixel) )

let compute view =
  Array.init (width * height) (fun k ->
      let cx, cy = position view (k mod width) (k / width) in
      escape_time cx cy
  )

let paint canvas points =
  let context = canvas##getContext Dom_html._2d_ in
  let image = context##createImageData width height in
  let set k color component =
    Dom_html.pixel_set image##.data ((4 * k) + component) color
  in
  Array.iteri
    (fun k n ->
      let wave shift =
        if n = steps
        then 0
        else int_of_float (127. *. (1. +. sin ((0.15 *. float n) +. shift)))
      in
      set k (wave 4.6) 0;
      set k (wave 3.8) 1;
      set k (wave 3.) 2;
      set k 255 3
    )
    points;
  context##putImageData image (Js.float 0.) (Js.float 0.)

let demo () =
  let canvas =
    D.canvas
      ~a:
        [ D.a_width width
        ; D.a_height height
        ; D.a_class ["mandelbrot"]
        ; D.a_role ["img"]
        ; D.a_aria "label" [[%i18n S.mandelbrot_label]]
        ]
      []
  in
  let dom = To_dom.of_canvas canvas in
  let view = ref first_view in
  let time, set_time = React.S.create 0 in
  let draw new_view =
    view := new_view;
    let points, ms = Times.measure (fun () -> compute new_view) in
    paint dom points; set_time ms
  in
  let zoom ev =
    let box = dom##getBoundingClientRect in
    let scale =
      float width /. Js.(to_float box##.right -. to_float box##.left)
    in
    let pixel position origin =
      int_of_float (scale *. Js.(to_float position -. to_float origin))
    in
    let x, y =
      position !view
        (pixel ev##.clientX box##.left)
        (pixel ev##.clientY box##.top)
    in
    draw {x; y; pixel = !view.pixel /. 3.}
  in
  Lwt.async (fun () ->
      Js_of_ocaml_lwt.Lwt_js_events.clicks dom (fun ev _ ->
          zoom ev; Lwt.return_unit
      )
  );
  Eliom.Client.onload (fun () -> draw first_view);
  [ canvas
  ; F.div
      ~a:[F.a_class ["row"]]
      [ F.button
          ~a:[F.a_onclick (fun _ -> draw first_view)]
          [F.txt [%i18n S.mandelbrot_reset]]
      ; F.span
          [R.txt (React.S.map (fun ms -> [%i18n S.mandelbrot_time ~ms]) time)]
      ]
  ]
