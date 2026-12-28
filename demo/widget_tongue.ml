open Eliom.Content.Html

let demo () =
  let update, move = React.E.create () in
  let button target text =
    F.button ~a:[F.a_onclick (fun _ -> move target)] [F.txt text]
  in
  let {Ot.Tongue.elt; _} =
    Ot.Tongue.tongue ~side:`Bottom
      ~stops:[`Px 0; `Full_content]
      ~init:(`Px 0) ~update
      [ F.div
          ~a:[F.a_class ["tongue-content"]]
          [ F.p [F.txt [%i18n S.tongue_content]]
          ; button (`Px 0) [%i18n S.tongue_close]
          ]
      ]
  in
  [ button `Full_content [%i18n S.tongue_open]
  ; (elt :> Html_types.div_content elt)
  ]
