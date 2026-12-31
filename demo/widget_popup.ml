open Eliom.Content.Html
open Lwt.Syntax

let demo () =
  let answer, set_answer = React.S.create "" in
  let ask () =
    let* tea =
      Ot.Popup.confirm
        [F.p [F.txt [%i18n S.popup_question]]]
        [F.txt [%i18n S.popup_yes]]
        [F.txt [%i18n S.popup_no]]
    in
    set_answer (if tea then [%i18n S.popup_tea] else [%i18n S.popup_no_tea]);
    Lwt.return_unit
  in
  [ F.button
      ~a:[F.a_onclick (fun _ -> Lwt.async ask)]
      [F.txt [%i18n S.popup_ask]]
  ; F.p [R.txt answer]
  ]
