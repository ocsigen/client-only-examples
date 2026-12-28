open Eliom.Content.Html

let demo () =
  let name, (name_value, _) =
    Ot.Form.reactive_input ~a:[F.a_placeholder [%i18n S.form_name]] ()
  in
  let password, input, _ =
    Ot.Form.password_input ~placeholder:[%i18n S.form_password] ()
  in
  let password_value, _ = Ot.Form.reactify_input input in
  let terms = Ot.Form.reactive_checkbox [F.txt [%i18n S.form_terms]] in
  let incomplete =
    React.S.l3
      (fun name password terms ->
        String.trim name = "" || String.length password < 8 || not terms
      )
      name_value password_value terms#value
  in
  let message, set_message = React.S.create "" in
  let sign_up _ =
    set_message [%i18n S.form_welcome ~name:(React.S.value name_value)]
  in
  [ name
  ; password
  ; terms#label
  ; Ot.Form.disableable_button
      ~a:[F.a_onclick sign_up]
      ~disabled:incomplete
      [F.txt [%i18n S.form_submit]]
  ; F.p [R.txt message]
  ]
