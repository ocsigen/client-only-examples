(* The style sheet is replaced with each page. A font declared there would be
   loaded again, and the text could first appear in another font. A font added
   by the program stays. *)

open Js_of_ocaml

let init () =
  if FontFace.is_supported ()
  then (
    let font =
      FontFace.create (Js.string "Work Sans")
        (Js.string "url(work-sans/work-sans.woff2)")
    in
    font##.weight := Js.string "400 600";
    font##.display := Js.string "swap";
    ignore (Dom_html.document##.fonts##add font)
  )
