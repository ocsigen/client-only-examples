(** The colors of the site, kept in the browser. *)

val hue : int React.S.t
val dark : bool React.S.t

val follow_hue : int React.S.t -> unit
(** From now on, the hue of the site is this signal. *)

val follow_dark : bool React.S.t -> unit

val attributes : unit -> [> `Style_Attr | `Class] Eliom.Content.Html.attrib list
(** For the element that contains the page *)
