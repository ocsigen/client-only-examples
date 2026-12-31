open Js_of_ocaml
open Eliom.Content.Html

let on_move set =
  F.a_oninput (fun ev ->
      let input = Js.Opt.bind ev##.target Dom_html.CoerceTo.input in
      Js.Opt.iter input (fun input ->
          Option.iter set (int_of_string_opt (Js.to_string input##.value))
      )
  )

let make ~label ?(min = 0) ~max value set =
  F.Raw.input
    ~a:
      [ F.a_input_type `Range
      ; F.a_aria "label" [label]
      ; F.a_input_min (`Number min)
      ; F.a_input_max (`Number max)
      ; F.a_value (string_of_int value)
      ; on_move set
      ]
    ()
