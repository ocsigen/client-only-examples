open Js_of_ocaml

type item = {id : string; title : string} [@@deriving yojson]
type items = item list [@@deriving yojson]

(* The storage is shared by all the applications of the same Web site. *)
let key = Js.string "book-search.reading-list"

(* The browser can refuse the access to its storage: the list then lasts as
   long as the page. *)
let with_storage f =
  try Js.Optdef.iter Dom_html.window##.localStorage f
  with Js_error.Exn e ->
    Console.console##warn (Js.string (Js_error.to_string e))

let load () =
  let items = ref [] in
  with_storage (fun storage ->
      Js.Opt.iter
        storage##(getItem key)
        (fun json ->
          match
            items_of_yojson (Yojson.Safe.from_string (Js.to_string json))
          with
          | Ok l -> items := l
          | Error _ | (exception Yojson.Json_error _) ->
              Console.console##warn (Js.string "Invalid reading list")
        )
  );
  !items

let items, set_items = React.S.create (load ())

let update f =
  let l = f (React.S.value items) in
  set_items l;
  with_storage (fun storage ->
      let json = Yojson.Safe.to_string (items_to_yojson l) in
      storage##setItem key (Js.string json)
  )

let has_id id item = item.id = id
let mem id = React.S.map (List.exists (has_id id)) items
let remove id = update (List.filter (Fun.negate (has_id id)))

let add item =
  update (fun l -> List.filter (Fun.negate (has_id item.id)) l @ [item])

(* Another tab of the browser changed the list *)
let () =
  ignore
    ( Dom_html.addEventListener Dom_html.window (Dom.Event.make "storage")
        (Dom_html.handler (fun _ ->
             set_items (load ());
             Js._true
         )
        )
        Js._false
      : Dom_html.event_listener_id
    )
