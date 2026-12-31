(* The same button, four loops: what happens to the clicks that come while the
   handler is running? *)

open Eliom.Content.Html
open Js_of_ocaml_lwt
open Lwt.Syntax

let lane button (name, loop, explanation) =
  let tasks = D.div ~a:[D.a_class ["tasks"]] [] in
  let count, set_count = React.S.create 0 in
  let handler _event _loop =
    (* A task of one second. The bar is animated by the style sheet. *)
    Manip.appendChild tasks (F.span ~a:[F.a_class ["task"]] []);
    let* () = Lwt_js.sleep 1. in
    set_count (React.S.value count + 1);
    Lwt.return_unit
  in
  Lwt.async (fun () -> loop (To_dom.of_button button) handler);
  let result n = [%i18n S.loops_count ~n ~several:(n > 1)] in
  F.div
    ~a:[F.a_class ["lane"]]
    [ F.p [F.code [F.txt name]; F.txt " "; F.txt explanation]
    ; tasks
    ; F.p ~a:[F.a_class ["count"]] [R.txt (React.S.map result count)]
    ]

let demo () =
  let button = D.button ~a:[D.a_class ["big"]] [D.txt [%i18n S.loops_button]] in
  let open Lwt_js_events in
  let lanes =
    [ "clicks", (fun b f -> clicks b f), [%i18n S.loops_clicks]
    ; ( "buffered_loop click"
      , (fun b f -> buffered_loop click b f)
      , [%i18n S.loops_buffered] )
    ; ( "async_loop click"
      , (fun b f -> async_loop click b f)
      , [%i18n S.loops_async] )
    ; ( "limited_loop click"
      , (fun b f -> limited_loop click ~elapsed_time:0.5 b f)
      , [%i18n S.loops_limited] )
    ]
  in
  button :: List.map (lane button) lanes
