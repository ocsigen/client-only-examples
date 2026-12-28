(* The same sentence in all the languages. Its function comes from the table of
   translations, with a typed parameter for each hole of the sentence. *)

open Eliom.Content.Html

let sentence n lang =
  I18n.Tr.S.apples ~lang () ~n ~one:(n = 1) ~several:(n > 1) ()

let demo () =
  let number, set_number = React.S.create 0 in
  let line lang =
    F.p
      ~a:[F.a_lang (I18n.string_of_language lang)]
      [ F.strong [F.txt (I18n.string_of_language lang)]
      ; F.txt " "
      ; R.txt (React.S.map (fun n -> sentence n lang) number)
      ]
  in
  Slider.make ~label:[%i18n S.apples_number] ~max:9 0 set_number
  :: F.p
       ~a:[F.a_class ["apples"]; F.a_aria "hidden" ["true"]]
       [ R.txt
           (React.S.map
              (fun n -> String.concat "" (List.init n (fun _ -> "🍎")))
              number
           )
       ]
  :: List.map line I18n.languages
