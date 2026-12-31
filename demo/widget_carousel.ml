open Eliom.Content.Html

let page text = F.div [F.txt text]

let demo () =
  let pages =
    List.map page
      [[%i18n S.carousel_1]; [%i18n S.carousel_2]; [%i18n S.carousel_3]]
  in
  let length = List.length pages in
  (* [change] moves the carousel, through the event [update] *)
  let update, change = React.E.create () in
  let {Ot.Carousel.elt; pos; vis_elts; _} =
    Ot.Carousel.make ~a:[F.a_class ["demo-carousel"]] ~update pages
  in
  [ elt
  ; F.div
      ~a:[F.a_class ["carousel-controls"]]
      [ Ot.Carousel.previous
          ~a:[F.a_aria "label" [[%i18n S.carousel_previous]]]
          ~change ~pos []
      ; Ot.Carousel.bullets ~change ~pos ~length ~size:vis_elts ()
      ; Ot.Carousel.next
          ~a:[F.a_aria "label" [[%i18n S.carousel_next]]]
          ~change ~pos ~vis_elts ~length []
      ]
  ]
