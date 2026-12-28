(* The pages seen since the program was loaded, and a page opened by the code *)

open Js_of_ocaml
open Eliom.Content.Html

let current_url () = Js.to_string Dom_html.window##.location##.href
let visited = ref [current_url ()]

(* Eliom calls it before the next change of page only: it has to ask again *)
let rec record {Eliom.Client.origin_uri; target_uri; _} =
  Eliom.Client.onchangepage record;
  if target_uri <> origin_uri then visited := target_uri :: !visited;
  Lwt.return_unit

let init () =
  visited := [current_url ()];
  Eliom.Client.onchangepage record

(* [change_page] takes a service and its parameters, like a link *)
let open_random_stop _ =
  let others = List.filter (( <> ) Stop.Services) Stop.all in
  let stop = List.nth others (Random.int (List.length others)) in
  Lwt.async (fun () -> Eliom.Client.change_page ~service:(Site.stop stop) () ())

let button () =
  F.button ~a:[F.a_onclick open_random_stop] [F.txt [%i18n S.navigation_open]]

let demo () =
  let last = List.filteri (fun i _ -> i < 5) !visited in
  [ F.p [F.strong [F.txt [%i18n S.navigation_count ~n:(List.length !visited)]]]
  ; F.p [F.txt [%i18n S.navigation_last]]
  ; F.ul
      ~a:[F.a_class ["visited"]]
      (List.map (fun url -> F.li [F.code [F.txt url]]) last)
  ; button ()
  ]
