open Js_of_ocaml

(* [Lwt_react.E.keep] will do it with the next version of lwt_react. Until then,
   what it keeps is lost after a GC, in JavaScript and in WebAssembly
   (https://github.com/ocsigen/lwt/pull/1168). *)
let forever event = Eliom.Lib.Dom_reference.retain Dom_html.window ~keep:event
