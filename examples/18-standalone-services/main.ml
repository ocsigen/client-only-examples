(* An application with several pages, without server: services created and
   implemented on the client. Links and forms to these services change the
   page without leaving the program, and the URL in the address bar. *)

open Eliom.Content.Html.F
module Service = Eliom.Standalone.Service

let main =
  Service.create ~path:(Eliom.Service.Path [""])
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let about =
  Service.create ~path:(Eliom.Service.Path ["about"])
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let item =
  Service.create ~path:(Eliom.Service.Path ["item"])
    ~meth:(Eliom.Service.Get (Eliom.Parameter.int "id"))
    ()

(* A POST service on the path of [main] *)
let message =
  Service.create_attached_post ~fallback:main
    ~post_params:(Eliom.Parameter.string "text")
    ()

let page title content =
  html
    (head (Eliom.Content.Html.F.title (txt title)) [])
    (body
       (nav
          [ a ~a:[a_id "home"] ~service:main [txt "Home"] ()
          ; txt " | "
          ; a ~a:[a_id "about"] ~service:about [txt "About"] ()
          ; txt " | "
          ; a ~a:[a_id "item42"] ~service:item [txt "Item 42"] 42
          ]
       :: h1 [txt title]
       :: content
       )
    )

let () =
  Eliom.Registration.Html.register ~service:main (fun () () ->
      Lwt.return
        (page "Home"
           [ Form.get_form
               ~a:[a_id "itemform"]
               ~service:item
               (fun id ->
                 [ Form.input ~input_type:`Number ~name:id Form.int
                 ; Form.input ~input_type:`Submit ~value:"Show item" Form.string
                 ]
               )
           ; Form.post_form
               ~a:[a_id "messageform"]
               ~service:message
               (fun text ->
                 [ Form.input ~input_type:`Text ~name:text Form.string
                 ; Form.input ~input_type:`Submit ~value:"Send" Form.string
                 ]
               )
               ()
           ]
        )
  );
  Eliom.Registration.Html.register ~service:about (fun () () ->
      Lwt.return (page "About" [p [txt "A client-only application."]])
  );
  Eliom.Registration.Html.register ~service:item (fun id () ->
      Lwt.return (page (Printf.sprintf "Item %d" id) [])
  );
  Eliom.Registration.Html.register ~service:message (fun () text ->
      Lwt.return (page "Message" [p [txt ("You sent: " ^ text)]])
  )

(* The first page: the one of the URL if a service matches it, the main page
   otherwise. *)
let () = Lwt.async (fun () -> Eliom.Standalone.start ~default:main)
