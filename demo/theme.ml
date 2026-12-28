open Js_of_ocaml
open Eliom.Content.Html

(* A signal that follows another one, which can be replaced. Its value is
   saved in the browser. *)
let followed name ~of_string ~to_string ~default =
  let init = Option.value ~default (Option.bind (Storage.get name) of_string) in
  let source, follow = React.S.create ~eq:( == ) (React.S.const init) in
  let signal = React.S.switch source in
  let save = React.E.map (fun v -> Storage.set name (to_string v)) in
  Keep.forever (save (React.S.changes signal));
  signal, fun s -> follow s

let hue, follow_hue =
  followed "hue" ~of_string:int_of_string_opt ~to_string:string_of_int
    ~default:212

let prefers_dark =
  Js.to_bool
    (Dom_html.window##matchMedia (Js.string "(prefers-color-scheme: dark)"))##.matches

let dark, follow_dark =
  followed "dark" ~of_string:bool_of_string_opt ~to_string:string_of_bool
    ~default:prefers_dark

let attributes () =
  [ R.a_style (React.S.map (Printf.sprintf "--hue: %d") hue)
  ; R.a_class (React.S.map (fun d -> [(if d then "dark" else "light")]) dark)
  ]
