(* A game of reflexes: wait for the green light, then click. *)

open Eliom.Content.Html
open Js_of_ocaml_lwt
open Lwt.Syntax

let demo ~success () =
  let light, set_light = React.S.create "off" in
  let message, say = React.S.create [%i18n S.reaction_start] in
  let pad =
    D.button
      ~a:[R.a_class (React.S.map (fun c -> ["reaction"; c]) light)]
      [R.txt message]
  in
  let show color text = set_light color; say text in
  let click () = Lwt_js_events.click (To_dom.of_button pad) in
  let rec play () =
    let* _ = click () in
    show "red" [%i18n S.reaction_wait];
    let* result =
      Lwt.pick
        [ (let* () = Lwt_js.sleep (1. +. Random.float 3.) in
           Lwt.return `Green
          )
        ; (let* _ = click () in
           Lwt.return `Too_early
          )
        ]
    in
    match result with
    | `Too_early ->
        show "off" [%i18n S.reaction_early];
        play ()
    | `Green ->
        show "green" [%i18n S.reaction_go];
        let start = Unix.gettimeofday () in
        let* _ = click () in
        let time = Unix.gettimeofday () -. start in
        let ms = Float.(to_int (round (1000. *. time))) in
        show "off" [%i18n S.reaction_result ~ms];
        success ();
        play ()
  in
  Lwt.async play; [pad]
