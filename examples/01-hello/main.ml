(* Static HTML built with the Tyxml combinators. With Tyxml_js, each element
   is a DOM node, created as soon as the expression is evaluated. *)

open Js_of_ocaml_tyxml.Tyxml_js.Html

let content =
  div
    ~a:[a_class ["greeting"]]
    [ h1 [txt "Hello from OCaml"]
    ; p
        [ txt "This page is generated in the browser by "
        ; a ~a:[a_href "https://ocsigen.org/tyxml/"] [txt "TyXML"]
        ; txt "."
        ]
    ; ul (List.map (fun s -> li [txt s]) ["typed"; "checked"; "valid"])
    ]

let () = Js_of_ocaml_tyxml.Tyxml_js.Register.body [content]
