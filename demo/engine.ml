open Js_of_ocaml

type t = Javascript | Webassembly

let all = [Javascript; Webassembly]
let name = function Javascript -> "JavaScript" | Webassembly -> "WebAssembly"

let current =
  match Sys.backend_type with
  | Other "wasm_of_ocaml" -> Webassembly
  | _ -> Javascript

let other = function Javascript -> Webassembly | Webassembly -> Javascript
let to_string = function Javascript -> "js" | Webassembly -> "wasm"

let switch () =
  Storage.set "engine" (to_string (other current));
  Dom_html.window##.location##reload

(* index.html forgets it before it loads the program, in case it does not work *)
let () = Storage.set "engine" (to_string current)
let can_switch = Storage.get "engine" <> None
