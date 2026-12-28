open Js_of_ocaml
open Eliom.Content.Html

let noon (year, month, day) =
  Js.to_float (new%js Js.date_hour year (month - 1) day 12)##getTime

let today () =
  let now = new%js Js.date_now in
  now##getFullYear, now##getMonth + 1, now##getDate

let days_from_today date =
  Float.to_int (Float.round ((noon date -. noon (today ())) /. 86_400_000.))

let demo () =
  let words = String.split_on_char ' ' in
  let intl =
    { Ot.Calendar.i_days = words [%i18n S.calendar_days]
    ; i_months = words [%i18n S.calendar_months]
    ; i_start = (match I18n.get_language () with En -> `Sun | Fr -> `Mon)
    }
  in
  let calendar, date = Ot.Calendar.make_date_picker ~init:(today ()) ~intl () in
  let sentence date =
    match days_from_today date with
    | 0 -> [%i18n S.calendar_today]
    | n when n < 0 -> [%i18n S.calendar_past]
    | n -> [%i18n S.calendar_result ~n ~several:(n > 1)]
  in
  [calendar; F.p [R.txt (React.S.map sentence date)]]
