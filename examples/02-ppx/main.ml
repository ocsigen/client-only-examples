(* The same page as 01-hello, written with the Tyxml ppx. The quotation uses
   the [Html] module in scope, here the DOM implementation of Tyxml_js. The
   HTML is parsed and checked at compile time. *)

open Js_of_ocaml_tyxml.Tyxml_js

let items =
  List.map
    (fun s -> [%html "<li>" [Html.txt s] "</li>"])
    ["typed"; "checked"; "valid"]

let content =
  [%html
    {|<div class="greeting">
        <h1>Hello from OCaml</h1>
        <p>This page is generated in the browser by
           <a href="https://ocsigen.org/tyxml/">TyXML</a>.</p>
        <ul>|}
      items
      {|</ul>
      </div>|}]

let () = Register.body [content]
