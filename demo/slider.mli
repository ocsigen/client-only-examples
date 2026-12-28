open Eliom.Content.Html

val make :
  label:string -> ?min:int -> max:int -> int -> (int -> unit) -> [> `Input] elt
(** [make ~label ~max value set] is a slider between [min] (0 by default) and
    [max], which calls [set] each time it moves. [label] is for screen readers. *)

val on_move : (int -> unit) -> [> `OnInput] attrib
(** For the sliders of a form *)
