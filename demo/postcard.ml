(* A page of its own for each postcard. The program computes it from its URL:
   there is nothing to store. *)

open Eliom.Content
open Html
open Eliom.Parameter

(* The service: a path, and typed parameters *)
let service =
  Eliom.Standalone.Service.create ~path:(Eliom.Service.Path ["postcard"])
    ~meth:(Eliom.Service.Get (string "to" ** string "message" ** int "hue"))
    ()

(* The style sheet computes the colors from this one *)
let style = Printf.sprintf "--card-hue: %d"

(* The names of the fields come from the service, and have a type: a slider of
   integers cannot be the field [to]. *)
let form () =
  let first_hue = 200 in
  let chosen_hue, set_hue = React.S.create first_hue in
  D.Form.get_form ~service (fun (recipient, (message, hue)) ->
      [ F.label
          [ F.txt [%i18n S.postcard_to]
          ; F.Form.input ~input_type:`Text ~name:recipient
              ~a:[F.a_required (); F.a_maxlength 30]
              ~value:"Grace" F.Form.string
          ]
      ; F.label
          [ F.txt [%i18n S.postcard_message]
          ; F.Form.textarea ~name:message
              ~a:[F.a_required (); F.a_maxlength 200]
              ()
          ]
      ; F.label
          [ F.txt [%i18n S.postcard_hue]
            (* Not ~value, which comes before the maximum: the browser would limit it
             to 100 *)
          ; F.Form.input ~input_type:`Range ~name:hue
              ~a:
                [ F.a_input_max (`Number 360)
                ; F.a_value (string_of_int first_hue)
                ; F.a_class ["hue"]
                ; R.a_style (React.S.map style chosen_hue)
                ; Slider.on_move set_hue
                ]
              F.Form.int
          ]
      ; F.Form.input ~input_type:`Submit ~value:[%i18n S.postcard_send]
          F.Form.string
      ]
  )

(* Without the three parameters, or with a text instead of the color, these
   links do not compile. *)
let examples () =
  F.ul
    [ F.li
        [ F.a ~service
            [F.txt [%i18n S.postcard_ada]]
            ("Ada", ([%i18n S.postcard_ada_text], 280))
        ]
    ; F.li
        [ F.a ~service
            [F.txt [%i18n S.postcard_alan]]
            ("Alan", ([%i18n S.postcard_alan_text], 120))
        ]
    ]

let card recipient message hue =
  F.div
    ~a:[F.a_class ["postcard"]; F.a_style (style hue)]
    [ F.div
        [ F.p [F.txt [%i18n S.postcard_dear ~name:recipient]]
        ; F.p [F.txt message]
        ]
    ; F.div ~a:[F.a_class ["stamp"]] [F.txt "λ"]
    ]

(* [page] adds the header and the menu of the site *)
let register ~page =
  Eliom.Registration.Html.register ~service
    (fun (recipient, (message, hue)) () ->
      let title = [%i18n S.postcard_title ~name:recipient] in
      Lwt.return (page ~title [card recipient message hue])
  )

let demo ~on_send () =
  let form = form () in
  Lwt.async (fun () ->
      Js_of_ocaml_lwt.Lwt_js_events.submits (To_dom.of_form form) (fun _ _ ->
          on_send (); Lwt.return_unit
      )
  );
  [form; F.p [F.txt [%i18n S.services_links]]; examples ()]
