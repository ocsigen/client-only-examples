open Js_of_ocaml
open Eliom.Content.Html
open Lwt.Syntax

let demo () =
  let result, set_result = React.S.create "" in
  (* An application would send the file, and the part to keep *)
  let upload ?progress:_ ?cropping:_ file =
    let name = Js.to_string file##.name and size = file##.size / 1000 in
    set_result [%i18n S.picture_result ~name ~size];
    Lwt.return_unit
  in
  let form =
    let* form =
      Ot.Picture_uploader.mk_form ~crop:(Some 1.)
        ~input:([], [F.txt [%i18n S.picture_choose]])
        ~submit:([], [F.txt [%i18n S.picture_send]])
        upload
    in
    Lwt.return [form]
  in
  [ Ot.Spinner.with_spinner_no_lwt ~a:[F.a_class ["picture"]] form
  ; F.p [R.txt result]
  ]
