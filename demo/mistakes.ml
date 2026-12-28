(* Three programs that do not compile, and why. The messages are checked by
   the tests of the directory [mistakes]. *)

open Eliom.Content.Html

let mistakes () =
  [ [%i18n S.mistake_list], Sources.list_ml, Sources.list_expected
  ; ( [%i18n S.mistake_attribute]
    , Sources.attribute_ml
    , Sources.attribute_expected )
  ; [%i18n S.mistake_image], Sources.image_ml, Sources.image_expected
  ]

let section ~success () =
  let mistakes = mistakes () in
  let selected, select = React.S.create 0 in
  let seen = ref [0] in
  let choose i _ =
    select i;
    if not (List.mem i !seen) then seen := i :: !seen;
    if List.compare_lengths !seen mistakes = 0 then success ()
  in
  let button i (title, _, _) =
    let pressed s = [string_of_bool (s = i)] in
    F.button
      ~a:
        [ F.a_onclick (choose i)
        ; R.a_aria "pressed" (React.S.map pressed selected)
        ]
      [F.txt title]
  in
  let panel i (_, source, answer) =
    F.div
      ~a:
        [ F.a_class ["two-columns"]
        ; R.filter_attrib (F.a_hidden `Hidden) (React.S.map (( <> ) i) selected)
        ]
      [ F.div [F.h3 [F.txt [%i18n S.mistake_you_write]]; Ui.code (snd source)]
      ; F.div [F.h3 [F.txt [%i18n S.mistake_answer]]; Ui.plain (snd answer)]
      ]
  in
  F.section
    ~a:[F.a_class ["demo"]]
    (F.h2 [F.txt [%i18n S.html_mistakes]]
     :: F.p [F.txt [%i18n S.html_mistakes_help]]
     :: F.div ~a:[F.a_class ["row"]] (List.mapi button mistakes)
     :: List.mapi panel mistakes
    @ Ui.how [%i18n S.html_mistakes_how]
    )
