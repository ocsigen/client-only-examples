open Eliom.Content.Html

let progress () =
  let total = List.length Stop.all in
  let text l = [%i18n S.stars ~done_:(List.length l) ~total] in
  R.txt (React.S.map text Missions.accomplished)

let start_again ?stop () =
  let nothing_done = React.S.map (( = ) []) Missions.accomplished in
  let start _ =
    Times.forget ();
    Missions.reset ();
    (* The page of a stop remembers what the visitor has done *)
    if stop <> None
    then Lwt.async (fun () -> Eliom.Client.change_page ~service:Site.home () ())
  in
  F.button
    ~a:
      [ F.a_class ["start-again"]
      ; R.filter_attrib (F.a_hidden `Hidden) nothing_done
      ; F.a_onclick start
      ]
    [F.txt [%i18n S.start_again]]

(* A class for the stops whose mission is done *)
let done_class name stop =
  let classes accomplished = if accomplished then [name; "done"] else [name] in
  R.a_class (React.S.map classes (Missions.is_done stop))

let ocsigen = "https://ocsigen.org/"

(* The menu: a drawer of Ocsigen Toolkit *)
let menu current =
  let item stop =
    let here =
      if current = Some stop then [F.a_aria "current" ["page"]] else []
    in
    F.li
      [ F.a ~service:(Site.stop stop)
          ~a:(done_class "stop" stop :: here)
          [F.txt (Stop.title stop)]
          ()
      ]
  in
  Ot.Drawer.drawer ~position:`Right
    [ F.nav
        [ F.p [progress ()]
        ; start_again ?stop:current ()
        ; F.a ~service:Site.home [F.txt [%i18n S.home]] ()
        ; F.ol (List.map item Stop.all)
        ; Ui.external_link ocsigen [%i18n S.back_to_ocsigen]
        ]
    ]

(* The mission is done after the change of page: the new page shows it *)
let change_language _ =
  let change () =
    Lwt.map (fun () -> Missions.complete Languages) (Language.change ())
  in
  Lwt.async change

(* Like the header of ocsigen.org: the logo goes back there *)
let header current =
  let drawer, open_menu, _ = menu current in
  let dot stop =
    F.a ~service:(Site.stop stop)
      ~a:
        [ done_class "dot" stop
        ; F.a_title (Stop.title stop)
        ; F.a_aria "label" [Stop.title stop]
        ]
      [] ()
  in
  let logo = F.img ~src:(Ui.uri "ocsigen-white.svg") ~alt:"Ocsigen" () in
  [ F.header
      [ F.div
          ~a:[F.a_class ["logo"]]
          [ F.Raw.a
              ~a:[F.a_href ocsigen; F.a_title [%i18n S.back_to_ocsigen]]
              [logo]
          ; F.a ~service:Site.home
              ~a:[F.a_class ["brand"]]
              [F.txt [%i18n S.brand]]
              ()
          ]
      ; F.div
          ~a:[F.a_class ["progress"]]
          [ F.div ~a:[F.a_class ["dots"]] (List.map dot Stop.all)
          ; F.span [progress ()]
          ]
      ; F.button
          ~a:
            [ F.a_class ["language"]
            ; F.a_lang (I18n.string_of_language (Language.other ()))
            ; F.a_onclick change_language
            ]
          [F.txt [%i18n S.other_language]]
      ; F.button
          ~a:
            [ F.a_class ["menu"]
            ; F.a_aria "label" [[%i18n S.menu]]
            ; F.a_onclick (fun _ -> open_menu ())
            ]
          [F.txt "☰"]
      ]
  ; drawer
  ]

let page ?stop ~title content =
  F.html
    ~a:[F.a_lang (I18n.string_of_language (I18n.get_language ()))]
    (F.head
       (F.title (F.txt (title ^ " · " ^ [%i18n S.brand])))
       [ F.meta
           ~a:
             [ F.a_name "viewport"
             ; F.a_content "width=device-width, initial-scale=1"
             ]
           ()
       ; F.link ~rel:[`Icon] ~href:(Ui.uri "ocsigen-bubbles.svg") ()
       ; F.css_link ~uri:(Ui.uri "style.css") ()
       ]
    )
    (F.body ~a:(Theme.attributes ()) (header stop @ [F.main content]))

(* It follows the reader, and says when the mission is done *)
let mission stop =
  let next =
    match Stop.next stop with
    | Some next ->
        F.a ~service:(Site.stop next) [F.txt [%i18n S.next_stop]; F.txt " →"] ()
    | None -> F.a ~service:Site.home [F.txt [%i18n S.home]] ()
  in
  let title accomplished =
    if accomplished then [%i18n S.mission_done] else [%i18n S.mission]
  in
  F.aside
    ~a:[done_class "mission" stop]
    [ F.p
        ~a:[F.a_role ["status"]]
        [F.strong [R.txt (React.S.map title (Missions.is_done stop))]]
    ; F.p ~a:[F.a_class ["what"]] (Ui.rich (Stop.mission stop))
    ; next
    ]

let neighbour label = function
  | None -> F.span []
  | Some stop ->
      F.a ~service:(Site.stop stop)
        [ F.small [F.txt label]
        ; F.strong [F.txt (Stop.title stop)]
        ; F.span [F.txt (Stop.teaser stop)]
        ]
        ()

let stop stop content =
  let title = Stop.title stop in
  let number =
    Printf.sprintf "%d/%d" (Stop.number stop) (List.length Stop.all)
  in
  page ~stop ~title
    ([ F.p ~a:[F.a_class ["number"]] [F.txt number]
     ; F.h1 [F.txt title]
     ; F.p ~a:[F.a_class ["lead"]] (Ui.rich (Stop.lead stop))
     ; mission stop
     ]
    @ content
    @ [ F.p
          ~a:[F.a_class ["further"]]
          (Ui.external_link (Stop.guide stop) [%i18n S.guide]
          :: List.map
               (fun url -> Ui.external_link url [%i18n S.example])
               (Option.to_list (Stop.example stop))
          )
      ; F.nav
          ~a:[F.a_class ["neighbours"]]
          [ neighbour [%i18n S.previous_stop] (Stop.previous stop)
          ; neighbour [%i18n S.next_stop] (Stop.next stop)
          ]
      ]
    )
