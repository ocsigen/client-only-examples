(* Event handlers as attributes. A Tyxml_js handler receives the DOM event and
   returns a boolean: [false] cancels the default action of the browser. *)

open Js_of_ocaml
open Js_of_ocaml_tyxml.Tyxml_js

let count = ref 0

(* The text node displaying the counter. Without a reactive signal, we update
   it by hand through the DOM. *)
let display = Html.txt "0"

let increment _ =
  incr count;
  (To_dom.of_pcdata display)##.data := Js.string (string_of_int !count);
  true

let content =
  Html.(
    div
      [ p [txt "Clicks: "; display]
      ; button ~a:[a_id "incr"; a_onclick increment] [txt "Click me"]
      ]
  )

let () = Register.body [content]
