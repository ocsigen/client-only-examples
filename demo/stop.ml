type t =
  | Html
  | Events
  | Drawing
  | Reactive
  | Widgets
  | Services
  | Books
  | Languages
  | Wasm

let all =
  [Html; Events; Drawing; Reactive; Widgets; Services; Books; Languages; Wasm]

let index stop = Option.get (List.find_index (( = ) stop) all)
let number stop = index stop + 1
let next stop = List.nth_opt all (index stop + 1)

let previous stop =
  if stop = Html then None else List.nth_opt all (index stop - 1)

let to_string = function
  | Html -> "html"
  | Events -> "events"
  | Drawing -> "drawing"
  | Reactive -> "signals"
  | Widgets -> "widgets"
  | Services -> "pages"
  | Books -> "books"
  | Languages -> "languages"
  | Wasm -> "webassembly"

let title = function
  | Html -> [%i18n S.html_title]
  | Events -> [%i18n S.events_title]
  | Drawing -> [%i18n S.drawing_title]
  | Reactive -> [%i18n S.reactive_title]
  | Widgets -> [%i18n S.widgets_title]
  | Services -> [%i18n S.services_title]
  | Books -> [%i18n S.books_title]
  | Languages -> [%i18n S.languages_title]
  | Wasm -> [%i18n S.wasm_title]

let teaser = function
  | Html -> [%i18n S.html_teaser]
  | Events -> [%i18n S.events_teaser]
  | Drawing -> [%i18n S.drawing_teaser]
  | Reactive -> [%i18n S.reactive_teaser]
  | Widgets -> [%i18n S.widgets_teaser]
  | Services -> [%i18n S.services_teaser]
  | Books -> [%i18n S.books_teaser]
  | Languages -> [%i18n S.languages_teaser]
  | Wasm -> [%i18n S.wasm_teaser]

let lead = function
  | Html -> [%i18n S.html_lead]
  | Events -> [%i18n S.events_lead]
  | Drawing -> [%i18n S.drawing_lead]
  | Reactive -> [%i18n S.reactive_lead]
  | Widgets -> [%i18n S.widgets_lead]
  | Services -> [%i18n S.services_lead]
  | Books -> [%i18n S.books_lead]
  | Languages -> [%i18n S.languages_lead]
  | Wasm -> [%i18n S.wasm_lead]

let mission = function
  | Html -> [%i18n S.html_mission]
  | Events -> [%i18n S.events_mission]
  | Drawing -> [%i18n S.drawing_mission]
  | Reactive -> [%i18n S.reactive_mission]
  | Widgets -> [%i18n S.widgets_mission]
  | Services -> [%i18n S.services_mission]
  | Books -> [%i18n S.books_mission]
  | Languages -> [%i18n S.languages_mission]
  | Wasm -> [%i18n S.wasm_mission]

let guide stop =
  let section name =
    "https://ocsigen.org/tuto/dev/basics-client.html#" ^ name
  in
  match stop with
  | Html -> section "html"
  | Events | Drawing -> section "events"
  | Reactive -> section "reactive"
  | Widgets -> section "widgets"
  | Services -> section "pages"
  | Books -> section "api"
  | Languages -> "https://ocsigen.org/ocsigen-i18n/"
  | Wasm -> section "first"

let example stop =
  let directory name =
    Some
      ("https://github.com/ocsigen/client-only-examples/tree/main/examples/"
     ^ name
      )
  in
  match stop with
  | Html -> directory "05-svg"
  | Events -> directory "04-lwt-events"
  | Drawing -> directory "22-drag"
  | Reactive -> directory "06-react"
  | Widgets -> directory "10-ot-popup"
  | Services -> directory "18-standalone-services"
  | Books -> directory "24-book-search"
  | Languages -> None
  | Wasm -> directory "01-hello"
