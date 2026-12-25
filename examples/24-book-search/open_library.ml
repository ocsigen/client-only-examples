open Lwt.Syntax

type id = string

type book =
  { id : id
  ; title : string
  ; authors : string list
  ; year : int option
  ; cover : Eliom.Content.Html.uri option
  }

exception Unexpected_answer of string

(* The services *)

let prefix = "https://openlibrary.org"

let search_service =
  Eliom.Service.extern ~prefix ~path:["search.json"]
    ~meth:
      (Eliom.Service.Get
         Eliom.Parameter.(string "q" ** string "fields" ** int "limit")
      )
    ()

let work_service =
  Eliom.Service.extern ~prefix ~path:["works"; ""]
    ~meth:(Eliom.Service.Get Eliom.Parameter.(suffix (string "file")))
    ()

let cover_service =
  Eliom.Service.extern ~prefix:"https://covers.openlibrary.org"
    ~path:["b"; "id"; ""]
    ~meth:(Eliom.Service.Get Eliom.Parameter.(suffix (string "file")))
    ()

(* The JSON of the answers: the types have the names of the fields. *)

type doc =
  { key : string
  ; title : string
  ; author_name : string list [@default []]
  ; first_publish_year : int option [@default None]
  ; cover_i : int option [@default None]
  }
[@@deriving of_yojson {strict = false}]

type search_result = {docs : doc list} [@@deriving of_yojson {strict = false}]

(* In this API, a text is a string, or an object with a field [value]. *)
type text = string

let text_of_yojson = function
  | `String s -> Ok s
  | `Assoc fields -> (
    match List.assoc_opt "value" fields with
    | Some (`String s) -> Ok s
    | _ -> Error "text"
  )
  | _ -> Error "text"

type work = {description : text option [@default None]}
[@@deriving of_yojson {strict = false}]

let decode of_yojson text =
  match of_yojson (Yojson.Safe.from_string text) with
  | Ok v -> v
  | Error field -> raise (Unexpected_answer field)
  | exception Yojson.Json_error msg -> raise (Unexpected_answer msg)

let book_of_doc doc =
  { id = Filename.basename doc.key (* /works/OL16811357W *)
  ; title = doc.title
  ; authors = doc.author_name
  ; year = doc.first_publish_year
  ; cover =
      Option.map
        (fun n ->
          Eliom.Content.Html.F.make_uri ~service:cover_service
            (Printf.sprintf "%d-M.jpg" n)
        )
        doc.cover_i
  }

(* The requests *)

let search query =
  let fields = "key,title,author_name,first_publish_year,cover_i" in
  let+ text =
    Eliom.Client.call_service ~service:search_service (query, (fields, 10)) ()
  in
  List.map book_of_doc (decode search_result_of_yojson text).docs

let find id =
  let+ books = search ("key:/works/" ^ id) in
  List.nth_opt books 0

let description id =
  Lwt.catch
    (fun () ->
      let+ text =
        Eliom.Client.call_service ~service:work_service (id ^ ".json") ()
      in
      (decode work_of_yojson text).description
    )
    (function
      | Eliom.Request.Failed_request _ -> Lwt.return_none
      | exn -> Lwt.reraise exn
      )
