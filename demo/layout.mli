(** What all the pages have in common *)

open Eliom.Content.Html

val done_class : string -> Stop.t -> [> `Class] attrib
(** [done_class name stop] is the class [name], and also [done] when the
    mission of [stop] is done. *)

val start_again : ?stop:Stop.t -> unit -> [> `Button] elt
(** A button that forgets the missions accomplished, and the times. It is hidden
    if no mission is accomplished. On the page of a stop, it also goes back to
    the first page. *)

val page :
     ?stop:Stop.t
  -> title:string
  -> Html_types.main_content_fun elt list
  -> [> `Html] elt

val mission : Stop.t -> [> `Aside] elt
(** Reminds the visitor of the mission of a stop, and says when it is done *)

val stop : Stop.t -> Html_types.main_content_fun elt list -> [> `Html] elt
(** The page of a stop, around its demos *)
