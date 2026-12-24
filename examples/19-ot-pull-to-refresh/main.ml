(* On a touch screen, pull the list down to add an item. The function given to
   the widget returns whether the refresh succeeded. *)

open Eliom.Content.Html
open Lwt.Syntax

let list = D.ul [F.li [F.txt "Item 1"]]

let refresh =
  let count = ref 1 in
  fun () ->
    let* () = Js_of_ocaml_lwt.Lwt_js.sleep 1. in
    incr count;
    Manip.insertFirstChild list (F.li [F.txt (Printf.sprintf "Item %d" !count)]);
    Lwt.return_true

let () = Manip.appendToBody (Ot.Pulltorefresh.make ~content:list refresh)
