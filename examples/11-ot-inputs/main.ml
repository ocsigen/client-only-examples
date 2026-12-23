(* Widgets that return their value as a React signal, next to the HTML
   element: the rest of the page can follow it with reactive nodes. *)

open Eliom.Content.Html

let () =
  Eliom.Client.onload @@ fun () ->
  let toggle, on = Ot.Toggle.make ~up_txt:"On" ~down_txt:"Off" () in
  let days = [|"Monday"; "Tuesday"; "Wednesday"; "Thursday"; "Friday"|] in
  let range, day = Ot.Range.make ~f:(Array.get days) (Array.length days) in
  Manip.appendChildren (Manip.Elt.body ())
    [ toggle
    ; F.p
        [ F.txt "The light is "
        ; R.txt (React.S.map (fun b -> if b then "on" else "off") on)
        ]
    ; range
    ; F.p [F.txt "Selected: "; R.txt (React.S.map (Array.get days) day)]
    ]
