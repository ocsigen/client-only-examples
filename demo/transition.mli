(** The animation between the pages: a widget of Ocsigen Toolkit *)

val install : unit -> unit
(** To call once, when the first page is displayed *)

val button : unit -> [> `Button] Eliom.Content.Html.elt
(** Turns the animation on or off. It is off at first if the user prefers
    reduced motion. *)
