open Eliom.Content.Html

let rich text =
  List.mapi
    (fun i s -> if i mod 2 = 0 then F.txt s else F.code [F.txt s])
    (String.split_on_char '`' text)

let token (kind, text) =
  let color name = F.span ~a:[F.a_class [name]] [F.txt text] in
  match kind with
  | Highlight.Other | Number -> F.txt text
  | Keyword -> color "keyword"
  | Upper -> color "upper"
  | Label -> color "label"
  | String -> color "string"
  | Comment -> color "comment"
  | Extension -> color "extension"

(* The keyboard can scroll the code, because it can have the focus *)
let pre content =
  F.pre ~a:[F.a_class ["source"]; F.a_tabindex 0] [F.code content]

let code source = pre (List.map token (Highlight.tokens source))
let plain text = pre [F.txt text]

(* All the pages are in the same directory: a relative URL works in all of them *)
let uri file = F.uri_of_string (fun () -> file)
let external_link url text = F.Raw.a ~a:[F.a_href url] [F.txt text]

let popup content =
  let close = F.span ~a:[F.a_aria "label" [[%i18n S.close]]] [F.txt "×"] in
  Lwt.async (fun () ->
      Lwt.map ignore
        (Ot.Popup.popup ~close_button:[close] ~close_on_background_click:true
           (fun _close -> Lwt.return (F.div content)
         )
        )
  )

let how text = [F.h3 [F.txt [%i18n S.how]]; F.p (rich text)]

let demo ~title ~help ~how:text ~files content =
  let file i (name, source) =
    let lines = List.length (String.split_on_char '\n' source) in
    F.details
      ~a:(if i = 0 then [F.a_open ()] else [])
      (F.summary
         [ F.strong [F.txt name]
         ; F.txt " "
         ; F.small [F.txt [%i18n S.lines ~n:lines]]
         ]
      )
      [code source]
  in
  F.section
    ~a:[F.a_class ["demo"]]
    [ F.h2 [F.txt title]
    ; F.p (rich help)
    ; F.div
        ~a:[F.a_class ["two-columns"]]
        [ F.div ~a:[F.a_class ["stage"]] content
        ; F.div
            (how text
            @ F.h3 [F.txt [%i18n S.code]]
              :: F.p ~a:[F.a_class ["note"]] [F.txt [%i18n S.code_all]]
              :: List.mapi file files
            )
        ]
    ]
