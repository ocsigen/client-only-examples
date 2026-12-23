(* A reactive list: ReactiveData.RList is a list that sends patches
   (insert, remove, update) instead of whole new values, so that only the
   changed DOM nodes are touched. *)

open Js_of_ocaml
open Js_of_ocaml_tyxml.Tyxml_js

(* Each item carries a unique number, so that two items with the same text
   are still distinct for [remove_eq]. *)
let items, handle = ReactiveData.RList.create []
let next_id = ref 0

let item_view ((_, text) as item) =
  Html.(
    li
      [ txt text
      ; button
          ~a:
            [ a_class ["remove"]
            ; a_onclick (fun _ ->
                  ReactiveData.RList.remove_eq (items, handle) item;
                  true
              )
            ]
          [txt "×"]
      ]
  )

let new_item = Html.input ~a:[Html.a_id "new"] ()

let add _ =
  let input = To_dom.of_input new_item in
  let text = String.trim (Js.to_string input##.value) in
  if text <> ""
  then (
    incr next_id;
    ReactiveData.RList.snoc (!next_id, text) handle;
    input##.value := Js.string ""
  );
  (* [false]: do not submit the form, which would reload the page. *)
  false

let count = React.S.map List.length (ReactiveData.RList.signal items)

let () =
  Register.body
    Html.
      [ form ~a:[a_onsubmit add] [new_item; button [txt "Add"]]
      ; R.Html.ul (ReactiveData.RList.map item_view items)
      ; p [R.Html.txt (React.S.map (Printf.sprintf "%d item(s)") count)]
      ]
