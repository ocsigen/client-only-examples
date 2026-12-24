(* External services: typed links, forms and HTTP requests to services that
   are not implemented by Eliom. The type of the parameters is checked at
   compile time. *)

open Js_of_ocaml
open Eliom.Content.Html
open Lwt.Syntax

let search =
  Eliom.Service.extern ~prefix:"https://duckduckgo.com" ~path:[""]
    ~meth:(Eliom.Service.Get (Eliom.Parameter.string "q"))
    ()

(* A static file served next to the page. *)
let data =
  Eliom.Service.extern
    ~prefix:(Js.to_string Dom_html.window##.location##.origin)
    ~path:["17-eliom-extern"; "data.json"]
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let result = D.p [F.txt "Not loaded"]

let load _ =
  Lwt.async (fun () ->
      let* text =
        Lwt.catch
          (fun () -> Eliom.Client.call_service ~service:data () ())
          (function
            | Eliom.Request.Failed_request status ->
                Console.console##error
                  (Js.string (Printf.sprintf "data.json: HTTP status %d" status));
                Lwt.return "Could not load the data"
            | exn -> Lwt.reraise exn
            )
      in
      Manip.replaceChildren result [F.txt text];
      Lwt.return_unit
  )

let () =
  Manip.appendChildren (Manip.Elt.body ())
    [ F.p
        [ F.a
            ~a:[F.a_id "link"]
            ~service:search
            [F.txt "Search for OCaml"]
            "OCaml"
        ]
    ; F.Form.get_form
        ~a:[F.a_id "form"]
        ~service:search
        (fun q ->
          [ F.Form.input ~input_type:`Text ~name:q F.Form.string
          ; F.Form.input ~input_type:`Submit ~value:"Search" F.Form.string
          ]
        )
    ; F.button ~a:[F.a_id "load"; F.a_onclick load] [F.txt "Load data.json"]
    ; result
    ]
