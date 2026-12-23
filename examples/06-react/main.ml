(* Reactive DOM with React signals. [Tyxml_js.R.Html] builds nodes whose
   text, attributes or children follow signals: the page updates itself when
   a signal changes, with no code that touches the DOM. *)

open Js_of_ocaml
open Js_of_ocaml_tyxml.Tyxml_js

let count, set_count = React.S.create 0
let name, set_name = React.S.create ""

let counter =
  Html.(
    div
      [ p
          [ txt "Clicks: "
          ; R.Html.txt (React.S.map string_of_int count)
          ; txt " ("
          ; R.Html.txt
              (React.S.map
                 (fun n -> if n mod 2 = 0 then "even" else "odd")
                 count
              )
          ; txt ")"
          ]
      ; button
          ~a:
            [ a_id "incr"
            ; a_onclick (fun _ ->
                  set_count (React.S.value count + 1);
                  true
              )
            ]
          [txt "+1"]
      ; button
          ~a:
            [ a_id "reset"
            ; a_onclick (fun _ -> set_count 0; true)
              (* An attribute present only when a signal is true: the button
                 is disabled when there is nothing to reset. *)
            ; R.filter_attrib (a_disabled ())
                (React.S.map (fun n -> n = 0) count)
            ]
          [txt "Reset"]
      ]
  )

let greeting =
  Html.(
    div
      [ input
          ~a:
            [ a_id "name"
            ; a_placeholder "Your name"
            ; a_oninput (fun ev ->
                  Js.Opt.iter
                    (Js.Opt.bind ev##.target Dom_html.CoerceTo.input)
                    (fun i -> set_name (Js.to_string i##.value));
                  true
              )
            ]
          ()
      ; p
          ~a:[R.filter_attrib (a_class ["empty"]) (React.S.map (( = ) "") name)]
          [ R.Html.txt
              (React.S.map
                 (fun s -> if s = "" then "Who are you?" else "Hello " ^ s ^ "!")
                 name
              )
          ]
      ]
  )

let () = Register.body [counter; greeting]
