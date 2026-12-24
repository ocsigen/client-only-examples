(* A form to choose, preview and crop a picture. The program gives the
   function that uploads it: it could send it to a Web API, with the area to
   keep. Here, it only displays what it would send. *)

open Js_of_ocaml
open Eliom.Content.Html
open Lwt.Syntax

let result = D.p [F.txt "No picture sent"]

let upload ?progress:_ ?cropping file =
  let top, right, bottom, left =
    match cropping with
    | Some cropping -> React.S.value cropping
    | None -> 0., 0., 0., 0.
  in
  Manip.replaceChildren result
    [ F.txt
        (Printf.sprintf
           "%s: %d bytes, without %.0f%% (top), %.0f%% (right), %.0f%% \
            (bottom), %.0f%% (left)"
           (Js.to_string file##.name)
           file##.size top right bottom left
        )
    ];
  Lwt.return_unit

let () =
  Lwt.async (fun () ->
      let* form =
        Ot.Picture_uploader.mk_form ~crop:(Some 1.)
          ~input:([], [F.txt "Choose a picture"])
          ~submit:([], [F.txt "Send"])
          upload
      in
      Manip.appendChildren (Manip.Elt.body ()) [form; result];
      Lwt.return_unit
  )
