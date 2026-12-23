(* Ot.Form: a reactive text input and checkbox, which come with a signal of
   their value, and a password input with a visibility toggle, which comes
   with a signal of its visibility. *)

open Eliom.Content.Html

let () =
  Eliom.Client.onload @@ fun () ->
  let name, (name_value, _set_name) =
    Ot.Form.reactive_input ~a:[F.a_id "name"; F.a_placeholder "Name"] ()
  in
  let terms =
    Ot.Form.reactive_checkbox
      ~a_inp:[F.a_id "terms"]
      [F.txt "I accept the terms"]
  in
  let password, _input, _visible =
    Ot.Form.password_input ~placeholder:"Password" ()
  in
  let ready =
    React.S.l2
      (fun name ok -> String.trim name <> "" && ok)
      name_value terms#value
  in
  Manip.appendChildren (Manip.Elt.body ())
    [ F.div [name]
    ; F.div [terms#label]
    ; password
    ; F.p
        [ R.txt
            (React.S.map
               (fun ok ->
                 if ok then "Ready to submit" else "Please fill in the form"
               )
               ready
            )
        ]
    ]
