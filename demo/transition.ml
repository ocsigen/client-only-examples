(* The animation between two pages. The widget is told about each change of page,
   with [Eliom.Client.onchangepage]. *)

open Js_of_ocaml
open Eliom.Content.Html
module Transition = Ot.Page_transition

module Slide = Transition.Make (struct
  type screenshot = Dom_html.element Js.t

  let screenshot_container screenshot =
    D.div
      ~a:[D.a_class ["ot-page-transition-ss-container"]]
      (List.map Of_dom.of_element (Option.to_list screenshot))
end)

(* A copy of a canvas is empty: draw the picture again *)
let copy_canvases original copy =
  let canvases root =
    List.filter_map
      (fun e -> Js.Opt.to_option (Dom_html.CoerceTo.canvas e))
      (Dom.list_of_nodeList (root##querySelectorAll (Js.string "canvas")))
  in
  List.iter2
    (fun original copy ->
      (copy##getContext Dom_html._2d_)##drawImage_fromCanvas
        original (Js.float 0.) (Js.float 0.)
    )
    (canvases original) (canvases copy)

(* The "screenshot" is a copy of the elements of the page, at the position
   where the page is scrolled *)
let take_screenshot callback =
  let body = Dom_html.document##.body in
  let copy = Dom_html.createDiv Dom_html.document in
  let _, scroll = Dom_html.getDocumentScroll () in
  copy##.className := Js.string "screenshot";
  copy##.style##.top := Js.string (Printf.sprintf "%.0fpx" (-.scroll));
  List.iter
    (fun node -> Dom.appendChild copy (node##cloneNode Js._true))
    (Dom.list_of_nodeList body##.childNodes);
  copy_canvases body copy;
  callback (copy :> Dom_html.element Js.t)

(* At first, as the visitor has asked in the settings of the system *)
let animated, set_animated =
  let reduced_motion =
    Dom_html.window##matchMedia (Js.string "(prefers-reduced-motion: reduce)")
  in
  React.S.create (not (Js.to_bool reduced_motion##.matches))

(* No animation for a link to the current page. Backward when the user comes
   back to a page of the history. *)
let animation_type {Eliom.Client.origin_uri; target_uri; origin_id; target_id; _}
    =
  if (not (React.S.value animated)) || origin_uri = target_uri
  then Transition.Nil
  else
    match target_id with
    | Some id when id < origin_id -> Backward
    | _ -> Forward

let install () =
  Slide.install_global_handler ~transition_duration:0.3 ~take_screenshot
    ~animation_type ()

let button () =
  let text animated =
    if animated then [%i18n S.transition_off] else [%i18n S.transition_on]
  in
  let change _ = set_animated (not (React.S.value animated)) in
  F.button ~a:[F.a_onclick change] [R.txt (React.S.map text animated)]
