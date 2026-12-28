(* Drawing with the mouse, a pen, or several fingers. *)

open Js_of_ocaml
open Js_of_ocaml_lwt
open Eliom.Content
open Lwt.Syntax

let rec escape () =
  let* event = Lwt_js_events.keydown Dom_html.document in
  if Dom_html.Keyboard_code.of_event event = Escape
  then Lwt.return_unit
  else escape ()

(* The whole life of a stroke, from the event that starts it *)
let stroke board strokes ~hue start =
  let position event =
    let origin = board##getBoundingClientRect in
    Printf.sprintf "%.1f,%.1f"
      Js.(to_float event##.clientX -. to_float origin##.left)
      Js.(to_float event##.clientY -. to_float origin##.top)
  in
  let path, set_path =
    React.S.create (Printf.sprintf "M%s l0,0" (position start))
  in
  let color = Printf.sprintf "hsl(%d, 80%%, 55%%)" hue in
  let line =
    Svg.D.path ~a:[Svg.R.a_d path; Svg.D.a_style ("stroke: " ^ color)] []
  in
  Svg.Manip.appendChild strokes line;
  (* Each finger has its own number *)
  let is_mine event = event##.pointerId = start##.pointerId in
  let rec wait event =
    let* ev = event board in
    if is_mine ev then Lwt.return_unit else wait event
  in
  (* The board gets the events of the pointer even outside of it *)
  board##setPointerCapture start##.pointerId;
  Lwt.pick
    [ Lwt_js_events.pointermoves board (fun ev _ ->
          if is_mine ev then set_path (React.S.value path ^ " L" ^ position ev);
          Lwt.return_unit
      )
    ; wait Lwt_js_events.pointerup
    ; (let* () = Lwt.pick [escape (); wait Lwt_js_events.pointercancel] in
       Svg.Manip.removeSelf line; Lwt.return_unit
      )
    ]

let demo ~success () =
  let strokes = Svg.D.g [] in
  let title = Svg.F.title (Svg.F.txt [%i18n S.drawing_label]) in
  let paper = Html.D.svg ~a:[Svg.F.a_class ["board"]] [title; strokes] in
  let board = Html.To_dom.of_element paper in
  let hue = ref 0 in
  Lwt.async (fun () ->
      (* [async_loop]: a second finger does not wait for the first one *)
      Lwt_js_events.(async_loop pointerdown) board (fun ev _ ->
          (* The main button of the mouse, a finger or a pen *)
          if ev##.button <> 0
          then Lwt.return_unit
          else (
            hue := !hue + 47;
            let+ () = stroke board strokes ~hue:!hue ev in
            if Svg.Manip.childLength strokes >= 3 then success ()
          )
      )
  );
  Html.F.
    [ paper
    ; button
        ~a:[a_onclick (fun _ -> Svg.Manip.removeChildren strokes)]
        [txt [%i18n S.drawing_clear]]
    ]
