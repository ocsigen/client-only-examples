open Js_of_ocaml

let key name = Js.string ("ocaml-tour." ^ name)

let with_storage ~default f =
  try Js.Optdef.case Dom_html.window##.localStorage (fun () -> default) f
  with Js_error.Exn e ->
    Console.console##warn (Js.string (Js_error.to_string e));
    default

let get name =
  with_storage ~default:None (fun storage ->
      Option.map Js.to_string (Js.Opt.to_option (storage##getItem (key name)))
  )

let set name value =
  with_storage ~default:() (fun storage ->
      storage##setItem (key name) (Js.string value)
  )

let remove name =
  with_storage ~default:() (fun storage -> storage##removeItem (key name))

let on_change f =
  let handler = Dom_html.handler (fun _ -> f (); Js._true) in
  ignore
    ( Dom_html.addEventListener Dom_html.window (Dom.Event.make "storage")
        handler Js._false
      : Dom_html.event_listener_id
    )
