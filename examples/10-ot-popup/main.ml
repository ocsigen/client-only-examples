(* Ot.Popup: modal windows, and a question whose answer is a Lwt value. *)

open Eliom.Content.Html
open Lwt.Syntax

let answer = D.p [F.txt "No answer yet"]

let open_popup _ =
  Lwt.async (fun () ->
      let* _popup =
        Ot.Popup.popup
          ~close_button:[F.txt "×"]
          (fun close ->
            Lwt.return
              (F.div
                 [ F.p [F.txt "Hello from a popup."]
                 ; F.button
                     ~a:[F.a_id "close"; F.a_onclick (fun _ -> Lwt.async close)]
                     [F.txt "OK"]
                 ]
              )
          )
      in
      Lwt.return_unit
  )

let ask _ =
  Lwt.async (fun () ->
      let* tea =
        Ot.Popup.confirm
          ~a:[F.a_id "question"]
          [F.txt "Would you like some tea?"]
          [F.txt "Yes"]
          [F.txt "No"]
      in
      Manip.replaceChildren answer
        [F.txt (if tea then "Tea it is." else "No tea.")];
      Lwt.return_unit
  )

let () =
  Eliom.Client.onload @@ fun () ->
  Manip.appendChildren (Manip.Elt.body ())
    [ F.button ~a:[F.a_id "open"; F.a_onclick open_popup] [F.txt "Open a popup"]
    ; F.button ~a:[F.a_id "ask"; F.a_onclick ask] [F.txt "Ask a question"]
    ; answer
    ]
