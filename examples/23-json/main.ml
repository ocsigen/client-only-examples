(* Calling a JSON API: read a list, create an item with a JSON body and a
   header, delete an item. JSONPlaceholder is a public API for tests: it
   answers as if the changes were done, but does not keep them.

   The JSON is converted from and to OCaml types by functions that
   ppx_deriving_yojson generates. *)

open Js_of_ocaml
open Eliom.Content.Html
open Lwt.Syntax

(* The fields of the JSON object that we do not use are ignored
   ([strict = false]). *)
type post = {id : int; title : string} [@@deriving of_yojson {strict = false}]
type posts = post list [@@deriving of_yojson]
type new_post = {userId : int; title : string} [@@deriving to_yojson]

let prefix = "https://jsonplaceholder.typicode.com"

let list_posts =
  Eliom.Service.extern ~prefix ~path:["posts"]
    ~meth:(Eliom.Service.Get Eliom.Parameter.(int "userId" ** int "_limit"))
    ()

let create_post =
  Eliom.Service.extern ~prefix ~path:["posts"]
    ~meth:
      (Eliom.Service.Post (Eliom.Parameter.unit, Eliom.Parameter.raw_post_data))
    ()

let delete_post =
  Eliom.Service.extern ~prefix ~path:["posts"; ""]
    ~meth:(Eliom.Service.Delete Eliom.Parameter.(suffix (int "id")))
    ()

exception Unexpected_answer of string

let decode of_yojson text =
  match of_yojson (Yojson.Safe.from_string text) with
  | Ok v -> v
  | Error field -> raise (Unexpected_answer field)
  | exception Yojson.Json_error msg -> raise (Unexpected_answer msg)

let get_posts user =
  let+ text = Eliom.Client.call_service ~service:list_posts (user, 3) () in
  decode posts_of_yojson text

(* A real API would check the token. The header is for this request only.
   Never write a secret in a client program, since everybody can read it: ask
   the user to log in, and use the token that the API gives. *)
let add_post new_post =
  let json = Yojson.Safe.to_string (new_post_to_yojson new_post) in
  let+ text =
    Eliom.Client.call_service ~service:create_post
      ~headers:["Authorization", "Bearer my-token"]
      () ("application/json", json)
  in
  decode post_of_yojson text

let remove_post id =
  (* No body: empty content type and content *)
  let+ _ = Eliom.Client.call_service ~service:delete_post id ("", "") in
  ()

(* The page *)

let status = D.p ~a:[F.a_id "status"; F.a_role ["status"]] []
let set_status s = Manip.replaceChildren status [F.txt s]
let list = D.ul []
let title = D.Raw.input ~a:[F.a_id "title"; F.a_required ()] ()

(* Contains all the inputs and buttons, to disable them together *)
let controls = D.fieldset []
let set_disabled b = (To_dom.of_fieldset controls)##.disabled := Js.bool b

(* Runs a request, and displays its errors. The user cannot start another one
   in the meantime: a double click does not create two posts. *)
let run request =
  let error = function
    | Eliom.Request.Failed_request 0 -> "The server cannot be reached."
    | Eliom.Request.Failed_request code ->
        Printf.sprintf "The server answered with error %d." code
    | Unexpected_answer msg -> "Unexpected answer: " ^ msg
    | exn -> Printexc.to_string exn
  in
  Lwt.async (fun () ->
      set_status "Loading...";
      set_disabled true;
      let+ message = Lwt.catch request (fun exn -> Lwt.return (error exn)) in
      set_disabled false; set_status message
  )

let show_post ({id; title} : post) =
  let item = D.li [F.txt (Printf.sprintf "%d. %s " id title)] in
  let delete _ =
    run (fun () ->
        let+ () = remove_post id in
        Manip.removeSelf item;
        Printf.sprintf "Post %d deleted." id
    )
  in
  Manip.appendChild item
    (F.button
       ~a:[F.a_class ["delete"]; F.a_aria "label" ["Delete"]; F.a_onclick delete]
       [F.txt "×"]
    );
  Manip.appendChild list item

let submit ev =
  (* The browser does not submit the form itself *)
  Dom.preventDefault ev;
  let input = To_dom.of_input title in
  run (fun () ->
      let+ post = add_post {userId = 1; title = Js.to_string input##.value} in
      show_post post;
      input##.value := Js.string "";
      Printf.sprintf "Post %d created." post.id
  )

let () =
  Manip.appendChildren controls
    [ list
    ; F.Raw.form
        ~a:[F.a_onsubmit submit]
        [ F.label [F.txt "Title: "; title]
        ; F.button ~a:[F.a_id "add"] [F.txt "Add a post"]
        ]
    ];
  Manip.appendChildren (Manip.Elt.body ()) [controls; status];
  run (fun () ->
      let+ posts = get_posts 1 in
      List.iter show_post posts;
      Printf.sprintf "%d posts loaded." (List.length posts)
  )
