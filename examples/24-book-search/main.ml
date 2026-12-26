(* A complete application: search for books in a public Web API, and keep a
   reading list in the browser. Three pages with their own URL, typed links
   and forms, a spinner during the requests, and reactive content. *)

open Eliom.Content.Html
open Lwt.Syntax
module Service = Eliom.Standalone.Service

(* The pages of the application *)

let home =
  Service.create ~path:(Eliom.Service.Path [""])
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let search =
  Service.create ~path:(Eliom.Service.Path ["search"])
    ~meth:(Eliom.Service.Get (Eliom.Parameter.string "q"))
    ()

let book =
  Service.create ~path:(Eliom.Service.Path ["book"])
    ~meth:(Eliom.Service.Get (Eliom.Parameter.string "id"))
    ()

(* Elements used in several pages *)

let page ?(query = "") title content =
  let css file = F.css_link ~uri:(F.uri_of_string (fun () -> file)) () in
  let count =
    React.S.map
      (fun l -> Printf.sprintf "Reading list (%d)" (List.length l))
      Reading_list.items
  in
  F.html
    (F.head
       (F.title (F.txt title))
       [css "../css/ot_spinner.css"; css "style.css"]
    )
    (F.body
       (F.header
          [ F.Form.get_form ~service:search (fun q ->
                [ F.Form.input
                    ~a:
                      [ F.a_placeholder "Title, author..."
                      ; F.a_aria "label" ["Search for books"]
                      ; F.a_minlength 3
                      ; F.a_required ()
                      ]
                    ~input_type:`Search ~name:q ~value:query F.Form.string
                ; F.Form.input ~input_type:`Submit ~value:"Search" F.Form.string
                ]
            )
          ; F.a ~a:[F.a_id "home"] ~service:home [R.txt count] ()
          ]
       :: F.h1 [F.txt title]
       :: content
       )
    )

(* The result of a request, with a spinner in the meantime *)
let loading request =
  let fail exn =
    let message =
      match exn with
      | Eliom.Request.Failed_request 0 -> "Open Library cannot be reached."
      | Eliom.Request.Failed_request code ->
          Printf.sprintf "Open Library answered with error %d." code
      | Open_library.Unexpected_answer msg -> "Unexpected answer: " ^ msg
      | exn -> Printexc.to_string exn
    in
    [F.p ~a:[F.a_class ["error"]] [F.txt message]]
  in
  Ot.Spinner.with_spinner_no_lwt ~fail (request ())

let cover {Open_library.cover; title; _} =
  match cover with
  | None -> []
  | Some src -> [F.img ~alt:("Cover of " ^ title) ~src ()]

let authors {Open_library.authors; year; _} =
  F.p
    [ F.txt (String.concat ", " authors)
    ; F.txt (Option.fold ~none:"" ~some:(Printf.sprintf " (%d)") year)
    ]

let toggle_button {Open_library.id; title; _} =
  let listed = Reading_list.mem id in
  let toggle _ =
    if React.S.value listed
    then Reading_list.remove id
    else Reading_list.add {id; title}
  in
  let label =
    React.S.map
      (function
        | true -> "Remove from my reading list"
        | false -> "Add to my reading list"
        )
      listed
  in
  F.button ~a:[F.a_class ["toggle"]; F.a_onclick toggle] [R.txt label]

(* The handlers of the services *)

(* The signals contain only data, and the HTML is built from them. A signal of
   HTML elements would fail: React compares the old and new values with [=],
   which raises an exception on the functions that the elements contain. *)
let home_page () () =
  let item {Reading_list.id; title} =
    F.li [F.a ~service:book [F.txt title] id]
  in
  let help = function
    | [] -> "Your reading list is empty. Search for a book."
    | _ -> ""
  in
  Lwt.return
    (page "Reading list"
       [ F.p [R.txt (React.S.map help Reading_list.items)]
       ; R.ul
           (ReactiveData.RList.map item
              (ReactiveData.RList.from_signal Reading_list.items)
           )
       ]
    )

let search_page query () =
  let result b =
    F.li
      (cover b
      @ [F.div [F.a ~service:book [F.txt b.Open_library.title] b.id; authors b]]
      )
  in
  let results () =
    let+ books = Open_library.search query in
    match books with
    | [] -> [F.p [F.txt "No book found."]]
    | _ -> [F.ul ~a:[F.a_class ["books"]] (List.map result books)]
  in
  Lwt.return (page ~query ("Search: " ^ query) [loading results])

let book_page id () =
  let details () =
    (* Two requests at the same time *)
    let+ book, description =
      Lwt.both (Open_library.find id) (Open_library.description id)
    in
    match book with
    | None -> [F.p [F.txt "This book does not exist."]]
    | Some b ->
        [ F.h2 [F.txt b.title]
        ; authors b
        ; F.p [toggle_button b]
        ; F.div (cover b)
        ; F.p
            ~a:[F.a_class ["description"]]
            [F.txt (Option.value description ~default:"No description.")]
        ]
  in
  Lwt.return (page "Book" [loading details])

let () =
  Eliom.Registration.Html.register ~service:home home_page;
  Eliom.Registration.Html.register ~service:search search_page;
  Eliom.Registration.Html.register ~service:book book_page;
  Lwt.async (fun () -> Eliom.Standalone.start ~default:home)
