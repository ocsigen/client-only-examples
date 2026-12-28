(* The widgets of Ocsigen Toolkit, each with its code in a popup *)

open Eliom.Content.Html

let card (title, help, (_, source), content) =
  let show _ = Ui.popup [F.h2 [F.txt title]; Ui.code source] in
  F.section
    ~a:[F.a_class ["widget"]]
    [ F.h2 [F.txt title]
    ; F.p [F.txt help]
    ; F.div ~a:[F.a_class ["stage"]] content
    ; F.p
        [ F.button
            ~a:[F.a_class ["show-code"]; F.a_onclick show]
            [F.txt [%i18n S.widgets_code]]
        ]
    ]

let widgets () =
  [ ( [%i18n S.color_title]
    , [%i18n S.color_help]
    , Sources.widget_color_ml
    , Widget_color.demo () )
  ; ( [%i18n S.popup_title]
    , [%i18n S.popup_help]
    , Sources.widget_popup_ml
    , Widget_popup.demo () )
  ; ( [%i18n S.carousel_title]
    , [%i18n S.carousel_help]
    , Sources.widget_carousel_ml
    , Widget_carousel.demo () )
  ; ( [%i18n S.calendar_title]
    , [%i18n S.calendar_help]
    , Sources.widget_calendar_ml
    , Widget_calendar.demo () )
  ; ( [%i18n S.form_title]
    , [%i18n S.form_help]
    , Sources.widget_form_ml
    , Widget_form.demo () )
  ; ( [%i18n S.tongue_title]
    , [%i18n S.tongue_help]
    , Sources.widget_tongue_ml
    , Widget_tongue.demo () )
  ; ( [%i18n S.picture_title]
    , [%i18n S.picture_help]
    , Sources.widget_picture_ml
    , Widget_picture.demo () )
  ]

let sections () =
  [ F.section [F.h2 [F.txt [%i18n S.how]]; F.p (Ui.rich [%i18n S.widgets_how])]
  ; F.div ~a:[F.a_class ["gallery"]] (List.map card (widgets ()))
  ; F.p [F.txt [%i18n S.widgets_more]]
  ]
