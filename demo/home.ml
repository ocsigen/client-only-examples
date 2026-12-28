(* The first page *)

open Eliom.Content.Html

(* Bubbles, animated by the style sheet. They burst with a click. *)
let bubbles () =
  let bubble i =
    let style =
      Printf.sprintf "--x: %d%%; --size: %dpx; --time: %ds; --delay: -%ds"
        (((i * 37) + 2) mod 100)
        (8 + (i * 5 mod 23))
        (12 + (i * 7 mod 15))
        (i * 11 mod 25)
    in
    let bubble = D.span ~a:[D.a_style style] [] in
    Lwt.async (fun () ->
        let open Lwt.Syntax in
        let+ _ = Js_of_ocaml_lwt.Lwt_js_events.click (To_dom.of_span bubble) in
        Manip.removeSelf bubble
    );
    bubble
  in
  F.div
    ~a:[F.a_class ["bubbles"]; F.a_aria "hidden" ["true"]]
    (List.init 16 bubble)

let start_link () =
  let link left =
    let stop, text =
      match left with
      | None | Some Stop.Html -> Stop.Html, [%i18n S.hero_start]
      | Some stop -> stop, [%i18n S.hero_continue]
    in
    F.a ~service:(Site.stop stop)
      ~a:[F.a_class ["start"]]
      [F.txt text; F.txt " →"]
      ()
  in
  R.node (React.S.map ~eq:( == ) link Missions.first_left)

let card stop =
  F.li
    [ F.a ~service:(Site.stop stop)
        ~a:[Layout.done_class "card" stop]
        [ F.span
            ~a:[F.a_class ["number"]]
            [F.txt (string_of_int (Stop.number stop))]
        ; F.strong [F.txt (Stop.title stop)]
        ; F.span [F.txt (Stop.teaser stop)]
        ]
        ()
    ]

let links () =
  let item (url, text) = F.li [Ui.external_link url text] in
  F.ul
    (List.map item
       [ "https://ocsigen.org/tuto/dev/basics.html", [%i18n S.next_client_server]
       ; "https://ocsigen.org/ocsigen-toolkit/", [%i18n S.next_toolkit]
       ; ( "https://github.com/ocsigen/client-only-examples/tree/main/demo"
         , [%i18n S.next_source] )
       ]
    )

let page () =
  Layout.page ~title:[%i18n S.hero_title]
    [ F.section
        ~a:[F.a_class ["hero"]]
        [ bubbles ()
        ; F.div
            [ F.h1 [F.txt [%i18n S.hero_title]]
            ; F.p ~a:[F.a_class ["lead"]] [F.txt [%i18n S.hero_lead]]
            ; F.p [start_link ()]
            ]
        ; F.img ~src:(Ui.uri "ocsigen-bubbles-animated.svg") ~alt:"" ()
        ]
    ; F.section
        [ F.h2 [F.txt [%i18n S.tour_title]]
        ; F.p [F.txt [%i18n S.tour_lead]]
        ; Layout.start_again ()
        ; F.ol ~a:[F.a_class ["cards"]] (List.map card Stop.all)
        ]
    ; F.section
        [ F.h2 [F.txt [%i18n S.next_title]]
        ; F.p [F.txt [%i18n S.next_lead]]
        ; links ()
        ]
    ]
