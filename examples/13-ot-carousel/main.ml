(* Ot.Carousel: pages that can be swiped, with bullets and buttons. The
   carousel is driven by a React event, and exposes its position as a
   signal. *)

open Eliom.Content.Html

let colours = ["tomato"; "gold"; "mediumseagreen"; "steelblue"]

let page colour =
  F.div
    ~a:[F.a_style ("height: 150px; background: " ^ colour)]
    [F.h2 [F.txt colour]]

let () =
  Eliom.Client.onload @@ fun () ->
  let update, change = React.E.create () in
  let length = List.length colours in
  let {Ot.Carousel.elt; pos; vis_elts; _} =
    Ot.Carousel.make ~update (List.map page colours)
  in
  Manip.appendChildren (Manip.Elt.body ())
    [ elt
    ; Ot.Carousel.bullets ~change ~pos ~length ()
    ; Ot.Carousel.previous ~a:[F.a_id "prev"] ~change ~pos [F.txt "Previous"]
    ; Ot.Carousel.next
        ~a:[F.a_id "next"]
        ~change ~pos ~vis_elts ~length
        [F.txt "Next"]
    ; F.p
        [F.txt "Page "; R.txt (React.S.map (fun p -> string_of_int (p + 1)) pos)]
    ]
