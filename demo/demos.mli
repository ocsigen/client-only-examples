(** The pages with something to play with *)

open Eliom.Content.Html

val page : Stop.t -> [> `Html] elt
val search_page : string -> [> `Html] elt

val postcard_page :
  title:string -> Html_types.div_content elt list -> [> `Html] elt
(** For {!Postcard.register} *)

val init : unit -> unit
(** To call once, when the program starts *)
