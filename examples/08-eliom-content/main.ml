(* Eliom's client-side HTML in a plain js_of_ocaml program: D nodes, Manip,
   and reactive nodes from Eliom.Content.Html.R. There is no Eliom server:
   the page runs Eliom in the "client app" mode of mobile applications, by
   defining [__eliom_server] and [__eliom_app_name] (see index.html). Eliom
   also adds a <base> element to the head of the page. *)

open Eliom.Content.Html

let count, set_count = React.S.create 0

(* A D node, so that Manip can find it again in the page. *)
let list = D.ul []

let add _ =
  let n = React.S.value count + 1 in
  set_count n;
  let item = D.li [F.txt (Printf.sprintf "Item %d " n)] in
  Manip.appendChild item
    (F.button
       ~a:[F.a_class ["remove"]; F.a_onclick (fun _ -> Manip.removeSelf item)]
       [F.txt "×"]
    );
  Manip.appendChild list item

(* Eliom only allows manipulating D nodes once its initial load is done. *)
let () =
  Eliom.Client.onload @@ fun () ->
  Manip.appendChildren (Manip.Elt.body ())
    [ F.button ~a:[F.a_id "add"; F.a_onclick add] [F.txt "Add"]
    ; list
    ; F.p [R.txt (React.S.map (Printf.sprintf "%d added") count)]
    ]
