(* Ot.Spinner: a placeholder displayed while a Lwt thread computes the
   content, here a slow (simulated) download. *)

open Eliom.Content.Html
open Lwt.Syntax

let slow_content () =
  let* () = Js_of_ocaml_lwt.Lwt_js.sleep 1. in
  Lwt.return [F.p [F.txt "Loaded!"]]

let () =
  Eliom.Client.onload @@ fun () ->
  Manip.appendToBody (Ot.Spinner.with_spinner_no_lwt (slow_content ()))
