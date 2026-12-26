(* An animation between the pages of an application: the page slides, over or
   under a picture of the previous one. Here the "screenshot" is a copy of the
   elements of the page. *)

open Js_of_ocaml
open Eliom.Content.Html
module Service = Eliom.Standalone.Service

let service path =
  Service.create ~path:(Eliom.Service.Path path)
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let main = service [""]
let other = service ["other"]

module Transition = Ot.Page_transition.Make (struct
  type screenshot = Dom_html.element Js.t

  let screenshot_container screenshot =
    D.div
      ~a:[F.a_class ["ot-page-transition-ss-container"]]
      (List.map Of_dom.of_element (Option.to_list screenshot))
end)

let take_screenshot callback =
  let copy = Dom_html.createDiv Dom_html.document in
  copy##.style##.display := Js.string "flow-root";
  copy##.style##.height := Js.string "100vh";
  copy##.style##.padding := Js.string "0 8px";
  copy##.style##.background := Js.string "white";
  Dom.list_of_nodeList Dom_html.document##.body##.childNodes
  |> List.iter (fun node -> Dom.appendChild copy (node##cloneNode Js._true));
  callback (copy :> Dom_html.element Js.t)

(* Backward when the user comes back to a page of the history *)
let animation_type {Eliom.Client.target_id; origin_id; _} =
  match target_id with
  | Some id when id < origin_id -> Ot.Page_transition.Backward
  | _ -> Ot.Page_transition.Forward

let page title link =
  F.html
    (F.head
       (F.title (F.txt title))
       [ F.css_link
           ~uri:(F.uri_of_string (fun () -> "../css/ot_page_transition.css"))
           ()
       ]
    )
    (F.body [F.h1 [F.txt title]; link])

let () =
  let register service title link =
    Eliom.Registration.Html.register ~service (fun () () ->
        Lwt.return (page title link)
    )
  in
  register main "Home"
    (F.p [F.a ~a:[F.a_id "other"] ~service:other [F.txt "Other page"] ()]);
  register other "Other"
    (F.p [F.a ~a:[F.a_id "main"] ~service:main [F.txt "Home"] ()]);
  Lwt.async (fun () -> Eliom.Standalone.start ~default:main);
  Transition.install_global_handler ~take_screenshot ~animation_type ()
