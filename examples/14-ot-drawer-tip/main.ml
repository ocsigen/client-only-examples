(* Ot.Drawer: a side menu, with its own toggle button. It closes with a
   click outside or a swipe.
   Ot.Tip: a tooltip attached to an element, closed by any click. *)

open Js_of_ocaml
open Eliom.Content.Html

let show_tip (origin : Dom_html.element Js.t) =
  let _tip, _close =
    Ot.Tip.display ~origin
      ~content:(fun _close ->
        [F.div [F.txt "This is a tip. Click anywhere to close it."]]
      )
      ()
  in
  ()

let () =
  Eliom.Client.onload @@ fun () ->
  let menu, _open, _close =
    Ot.Drawer.drawer [F.ul [F.li [F.txt "Home"]; F.li [F.txt "Settings"]]]
  in
  Manip.appendChildren (Manip.Elt.body ())
    [ menu
    ; F.p
        [ F.txt "Some text "
        ; F.button
            ~a:
              [ F.a_id "help"
              ; F.a_onclick (fun ev -> Js.Opt.iter ev##.currentTarget show_tip)
              ]
            [F.txt "?"]
        ]
    ]
