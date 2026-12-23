(* Date, time and colour pickers. Each returns a React signal. *)

open Eliom.Content.Html

let show_date (y, m, d) = Printf.sprintf "%04d-%02d-%02d" y m d
let show_time (h, m) = Printf.sprintf "%02d:%02d" h m

let show_colour (h, s, v) =
  let r, g, b = Ot.Color_picker.hsv_to_rgb h s v in
  (* Components between 0. and 255. *)
  let c = int_of_float in
  Printf.sprintf "#%02x%02x%02x" (c r) (c g) (c b)

let () =
  Eliom.Client.onload @@ fun () ->
  let calendar, date = Ot.Calendar.make_date_picker () in
  let clock, time, _back = Ot.Time_picker.make () in
  let picker, colour = Ot.Color_picker.make ~hsv:(210, 0.8, 0.8) () in
  Manip.appendChildren (Manip.Elt.body ())
    [ calendar
    ; F.p [F.txt "Date: "; R.txt (React.S.map show_date date)]
    ; clock
    ; F.p [F.txt "Time: "; R.txt (React.S.map show_time time)]
    ; picker
    ; F.p [F.txt "Colour: "; R.txt (React.S.map show_colour colour)]
    ]
