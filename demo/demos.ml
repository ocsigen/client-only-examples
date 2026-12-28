open Js_of_ocaml
open Eliom.Content.Html

let table_line key =
  List.find
    (String.starts_with ~prefix:(key ^ "\t"))
    (String.split_on_char '\n' (snd Sources.i18n_tsv))

(* [query] is None on the page of the stop, before the first search *)
let books ?query ~success () =
  Ui.demo ~title:[%i18n S.books_demo] ~help:[%i18n S.books_teaser]
    ~how:[%i18n S.books_how]
    ~files:Sources.[books_ml; open_library_ml; reading_list_ml]
    (Books.demo ?query ~success ())

(* Whether the visitor has just written a postcard, whose page is not
   displayed yet *)
let written = ref false

(* The demos of each stop. [success] says that its mission is done. *)
let demos stop ~success =
  match stop with
  | Stop.Html ->
      [ Mistakes.section ~success ()
      ; Ui.demo ~title:[%i18n S.html_flower] ~help:[%i18n S.html_flower_help]
          ~how:[%i18n S.html_flower_how] ~files:[Sources.flower_ml]
          (Flower.demo ())
      ]
  | Events ->
      [ Ui.demo ~title:[%i18n S.reaction_title] ~help:[%i18n S.reaction_help]
          ~how:[%i18n S.reaction_how] ~files:[Sources.reaction_ml]
          (Reaction.demo ~success ())
      ; Ui.demo ~title:[%i18n S.loops_title] ~help:[%i18n S.loops_help]
          ~how:[%i18n S.loops_how] ~files:[Sources.loops_ml] (Loops.demo ())
      ]
  | Drawing ->
      [ Ui.demo ~title:[%i18n S.drawing_demo] ~help:[%i18n S.drawing_help]
          ~how:[%i18n S.drawing_how] ~files:[Sources.drawing_ml]
          (Drawing.demo ~success ())
      ]
  | Reactive ->
      [ Ui.demo ~title:[%i18n S.budget_title] ~help:[%i18n S.budget_help]
          ~how:[%i18n S.budget_how]
          ~files:Sources.[budget_ml; slider_ml]
          (Budget.demo ~success ())
      ; Ui.demo ~title:[%i18n S.clock_title] ~help:[%i18n S.clock_help]
          ~how:[%i18n S.clock_how] ~files:[Sources.clock_ml] (Clock.demo ())
      ]
  | Widgets -> Gallery.sections ()
  | Services ->
      [ Ui.demo ~title:[%i18n S.services_demo] ~help:[%i18n S.services_help]
          ~how:[%i18n S.services_how]
          ~files:Sources.[postcard_ml; slider_ml]
          (Postcard.demo ~on_send:(fun () -> written := true) ())
      ; Ui.demo ~title:[%i18n S.navigation_title]
          ~help:[%i18n S.navigation_help] ~how:[%i18n S.navigation_how]
          ~files:Sources.[site_ml; main_ml; navigation_ml]
          (Navigation.demo ())
      ; Ui.demo ~title:[%i18n S.transition_title]
          ~help:[%i18n S.transition_help] ~how:[%i18n S.transition_how]
          ~files:[Sources.transition_ml]
          [ F.div
              ~a:[F.a_class ["row"]]
              [Transition.button (); Navigation.button ()]
          ]
      ]
  | Books -> [books ~success ()]
  | Languages ->
      [ Ui.demo ~title:[%i18n S.apples_title] ~help:[%i18n S.apples_help]
          ~how:[%i18n S.apples_how] ~files:[Sources.apples_ml] (Apples.demo ())
      ; F.section
          [F.h3 [F.txt [%i18n S.apples_table]]; Ui.plain (table_line "apples")]
      ]
  | Wasm ->
      [ Ui.demo ~title:[%i18n S.mandelbrot_title]
          ~help:[%i18n S.mandelbrot_help] ~how:[%i18n S.mandelbrot_how]
          ~files:[Sources.mandelbrot_ml] (Mandelbrot.demo ())
      ; Ui.demo ~title:[%i18n S.engine_title] ~help:[%i18n S.engine_lead]
          ~how:[%i18n S.engine_how]
          ~files:
            Sources.[formula_ml; engines_ml; times_ml; engine_ml; storage_ml]
          (Engines.demo ~success ())
      ]

let page stop =
  let success () = Missions.complete stop in
  Layout.stop stop (demos stop ~success)

let search_page query =
  let success () = Missions.complete Books in
  Layout.stop Books [books ~query ~success ()]

(* The page of a postcard *)

let copy_button () =
  let copied, set_copied = React.S.create false in
  let copy _ =
    let url = Dom_html.window##.location##.href in
    let set_copied () = set_copied true in
    ignore (Promise.map set_copied (Clipboard.clipboard ())##(writeText url))
  in
  let text copied =
    if copied then [%i18n S.postcard_copied] else [%i18n S.postcard_copy]
  in
  F.button ~a:[F.a_onclick copy] [R.txt (React.S.map text copied)]

let postcard_page ~title card =
  Eliom.Client.onload (fun () ->
      if !written then Missions.complete Services;
      written := false
  );
  Layout.page ~stop:Services ~title
    ((F.h1 [F.txt title] :: Layout.mission Services :: card)
    @ [ F.p [F.txt [%i18n S.postcard_share]]
      ; F.p
          ~a:[F.a_class ["row"]]
          (F.a ~service:(Site.stop Services) [F.txt [%i18n S.postcard_back]] ()
           (* It exists only in a secure page: https, or localhost *)
          :: (if Clipboard.is_supported () then [copy_button ()] else [])
          )
      ]
    )

(* The mission of the widgets: a new color for the site. The pause is there
   because a signal must not change during the update of another one. *)
let watch_color () =
  let complete _ =
    Lwt.async (fun () ->
        Lwt.map (fun () -> Missions.complete Widgets) (Lwt.pause ())
    )
  in
  Keep.forever (React.E.map complete (React.S.changes Theme.hue))

let congratulate () =
  let guide = "https://ocsigen.org/tuto/dev/basics-client.html" in
  let examples = "https://github.com/ocsigen/client-only-examples" in
  Ui.popup
    [ F.h2 [F.txt [%i18n S.all_done_title]]
    ; F.p [F.txt [%i18n S.all_done]]
    ; F.p [Ui.external_link guide [%i18n S.all_done_guide]]
    ; F.p [Ui.external_link examples [%i18n S.all_done_examples]]
    ]

let init () =
  watch_color ();
  Missions.on_all_done congratulate
