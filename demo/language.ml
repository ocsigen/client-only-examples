open Js_of_ocaml

let of_string s =
  match I18n.guess_language_of_string (String.lowercase_ascii s) with
  | language -> Some language
  | exception I18n.Unknown_language _ -> None

let of_browser () =
  Option.bind
    (Js.Opt.to_option Dom_html.window##.navigator##.language)
    (fun language -> of_string (Js.to_string language))

let init () =
  let saved = Option.bind (Storage.get "language") of_string in
  let language = if saved = None then of_browser () else saved in
  Option.iter I18n.set_language language

let other () = match I18n.get_language () with I18n.En -> I18n.Fr | Fr -> En

let change () =
  let language = other () in
  I18n.set_language language;
  Storage.set "language" (I18n.string_of_language language);
  Eliom.Client.change_page_uri ~replace:true
    (Js.to_string Dom_html.window##.location##.href)
