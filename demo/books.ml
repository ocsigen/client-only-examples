(* Search for books in a public Web API, and keep a reading list. The modules
   [Open_library] and [Reading_list] are the ones of examples/24-book-search. *)

open Eliom.Content.Html
open Lwt.Syntax

let search =
  Eliom.Standalone.Service.create ~path:(Eliom.Service.Path ["search"])
    ~meth:(Eliom.Service.Get (Eliom.Parameter.string "q"))
    ()

let form query =
  F.Form.get_form ~service:search (fun q ->
      [ F.Form.input ~input_type:`Search ~name:q ~value:query
          ~a:
            [ F.a_placeholder [%i18n S.books_placeholder]
            ; F.a_aria "label" [[%i18n S.books_demo]]
            ; F.a_minlength 3
            ; F.a_required ()
            ]
          F.Form.string
      ; F.Form.input ~input_type:`Submit ~value:[%i18n S.books_search]
          F.Form.string
      ]
  )

let suggestions () =
  let link query = [F.a ~service:search [F.txt query] query; F.txt " "] in
  F.p
    (F.txt [%i18n S.books_try]
    :: F.txt " "
    :: List.concat_map link ["OCaml"; "Alan Turing"; "Jules Verne"; "Camels"]
    )

(* The button changes with the reading list, wherever the book is removed *)
let toggle_button ~success {Open_library.id; title; _} =
  let listed = Reading_list.mem id in
  let toggle _ =
    if React.S.value listed
    then Reading_list.remove id
    else (
      Reading_list.add {id; title};
      success ()
    )
  in
  let label listed =
    if listed then [%i18n S.books_remove] else [%i18n S.books_add]
  in
  F.button ~a:[F.a_onclick toggle] [R.txt (React.S.map label listed)]

let book ~success ({Open_library.title; authors; year; cover; _} as b) =
  let year = Option.fold ~none:"" ~some:(Printf.sprintf " (%d)") year in
  F.li
    [ F.div
        ~a:[F.a_class ["cover"]]
        (List.map (fun src -> F.img ~alt:"" ~src ()) (Option.to_list cover))
    ; F.div
        [ F.strong [F.txt title]
        ; F.p [F.txt (String.concat ", " authors ^ year)]
        ; toggle_button ~success b
        ]
    ]

(* All the errors of the request arrive here *)
let error exn =
  let message =
    match exn with
    | Eliom.Request.Failed_request 0 -> [%i18n S.books_unreachable]
    | Eliom.Request.Failed_request code -> [%i18n S.books_error ~code]
    | Open_library.Unexpected_answer message ->
        [%i18n S.books_unexpected ~message]
    | exn -> [%i18n S.books_unexpected ~message:(Printexc.to_string exn)]
  in
  [F.p ~a:[F.a_class ["error"]] [F.txt message]]

let results ~success query =
  let request =
    let+ books = Open_library.search query in
    match books with
    | [] -> [F.p [F.txt [%i18n S.books_none]]]
    | _ -> [F.ul ~a:[F.a_class ["books"]] (List.map (book ~success) books)]
  in
  [ F.h3 [F.txt [%i18n S.books_results ~query]]
  ; Ot.Spinner.with_spinner_no_lwt ~fail:error request
  ]

let reading_list () =
  let item {Reading_list.id; title} =
    F.li
      [ F.txt title
      ; F.txt " "
      ; F.button
          ~a:
            [ F.a_onclick (fun _ -> Reading_list.remove id)
            ; F.a_aria "label" [[%i18n S.budget_remove ~name:title]]
            ]
          [F.txt "×"]
      ]
  in
  let empty l = if l = [] then [%i18n S.books_empty] else "" in
  [ F.h3 [F.txt [%i18n S.books_list]]
  ; F.p [F.txt [%i18n S.books_list_help]]
  ; F.p [R.txt (React.S.map empty Reading_list.items)]
  ; R.ul
      ~a:[F.a_class ["reading-list"]]
      (ReactiveData.RList.map item
         (ReactiveData.RList.from_signal Reading_list.items)
      )
  ]

let demo ?query ~success () =
  form (Option.value query ~default:"")
  :: suggestions ()
  :: Option.fold ~none:[] ~some:(results ~success) query
  @ reading_list ()
