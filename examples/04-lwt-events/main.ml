(* Events as Lwt threads, with Lwt_js_events. The loop [clicks] runs the
   handler for each click, one at a time: a click received while the handler
   is still running is ignored. Here we also disable the button meanwhile. *)

open Js_of_ocaml
open Js_of_ocaml_lwt
open Js_of_ocaml_tyxml.Tyxml_js
open Lwt.Syntax

let status = Html.txt "Idle"
let set_status s = (To_dom.of_pcdata status)##.data := Js.string s
let go = Html.(button ~a:[a_id "go"] [txt "Start a slow task"])

let () =
  Register.body Html.[p [txt "Status: "; status]; go];
  let button = To_dom.of_button go in
  Lwt.async (fun () ->
      Lwt_js_events.clicks button (fun _ _ ->
          button##.disabled := Js._true;
          set_status "Working...";
          let* () = Lwt_js.sleep 0.5 in
          set_status "Done";
          button##.disabled := Js._false;
          Lwt.return_unit
      )
  )
