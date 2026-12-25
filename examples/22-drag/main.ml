(* An interaction made of several events: drag a box with the mouse or a
   finger. The sequence "press, move, then release or press Escape" is written
   as such in one function, without global state: [Lwt.pick] waits for the
   first thread to finish, and cancels the others, which removes their event
   handlers. *)

open Js_of_ocaml
open Js_of_ocaml_lwt
open Js_of_ocaml_tyxml.Tyxml_js
open Lwt.Syntax

let status = Html.txt "Drag the box. Escape cancels."
let set_status s = (To_dom.of_pcdata status)##.data := Js.string s
let box = Html.(div ~a:[a_id "box"] [txt "Drag me"])

let move_to elt (x, y) =
  elt##.style##.left := Js.string (Printf.sprintf "%dpx" x);
  elt##.style##.top := Js.string (Printf.sprintf "%dpx" y)

let pointer ev =
  ( int_of_float (Js.to_float ev##.clientX)
  , int_of_float (Js.to_float ev##.clientY) )

let rec escape () =
  let* ev = Lwt_js_events.keydown Dom_html.document in
  if Dom_html.Keyboard_code.of_event ev = Escape
  then Lwt.return_unit
  else escape ()

(* Waits for an event of the pointer [id]: there is one for each finger *)
let rec wait_pointer id event =
  let* ev = event () in
  if ev##.pointerId = id then Lwt.return_unit else wait_pointer id event

(* The whole life of a drag, from the event that starts it *)
let drag elt start =
  let x0, y0 = pointer start in
  let id = start##.pointerId in
  let left, top = elt##.offsetLeft, elt##.offsetTop in
  (* The element gets the events of the pointer even outside of it *)
  elt##setPointerCapture id;
  Lwt.pick
    [ Lwt_js_events.pointermoves elt (fun ev _ ->
          ( if ev##.pointerId = id
            then
              let x, y = pointer ev in
              move_to elt (left + x - x0, top + y - y0)
          );
          Lwt.return_unit
      )
    ; (let* () = wait_pointer id (fun () -> Lwt_js_events.pointerup elt) in
       set_status
         (Printf.sprintf "Dropped at %d, %d" elt##.offsetLeft elt##.offsetTop);
       Lwt.return_unit
      )
    ; (let* () =
         Lwt.pick
           [ escape ()
           ; wait_pointer id (fun () -> Lwt_js_events.pointercancel elt)
           ]
       in
       move_to elt (left, top);
       set_status "Cancelled";
       Lwt.return_unit
      )
    ]

let () =
  Register.body Html.[p [status]; box];
  let elt = To_dom.of_div box in
  Lwt.async (fun () ->
      Lwt_js_events.pointerdowns elt (fun ev _ ->
          if ev##.button = 0 then drag elt ev else Lwt.return_unit
      )
  )
