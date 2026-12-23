(* Ot.Tongue: a panel that slides from a side of the screen, and stops at
   given positions. It follows the finger on touch screens, and can also be
   moved by a React event. *)

open Eliom.Content.Html

let show_stop = function
  | `Px n -> Printf.sprintf "%d px" n
  | `Percent n -> Printf.sprintf "%d%%" n
  | `Full_content -> "full content"

let () =
  Eliom.Client.onload @@ fun () ->
  let update, move = React.E.create () in
  let {Ot.Tongue.elt; stop_signal_after; _} =
    Ot.Tongue.tongue ~side:`Bottom
      ~stops:[`Px 70; `Full_content]
      ~update
      [ F.h2 [F.txt "A tongue"]
      ; F.p [F.txt "Drag me up and down, or use the buttons."]
      ]
  in
  Manip.appendChildren (Manip.Elt.body ())
    [ F.button
        ~a:[F.a_id "open"; F.a_onclick (fun _ -> move `Full_content)]
        [F.txt "Open"]
    ; F.button
        ~a:[F.a_id "close"; F.a_onclick (fun _ -> move (`Px 70))]
        [F.txt "Close"]
    ; F.p [F.txt "Position: "; R.txt (React.S.map show_stop stop_signal_after)]
    ];
  (* [elt] has the closed type [Html_types.div elt]: it cannot be put in the
     same list as other elements without a coercion. *)
  Manip.appendToBody elt
