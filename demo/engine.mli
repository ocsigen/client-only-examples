(** The two compiled versions of the site *)

type t = Javascript | Webassembly

val all : t list
val name : t -> string

val to_string : t -> string
(** A short name, for the storage and [index.html] *)

val current : t

val can_switch : bool
(** The browser must accept to store the choice. *)

val switch : unit -> unit
(** Loads the page again with the other one (see [index.html]). *)
