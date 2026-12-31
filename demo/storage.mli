(** The storage of the browser. It is shared by all the applications of the
    Web site: the names have a prefix. *)

val get : string -> string option

val set : string -> string -> unit
(** Does nothing if the browser refuses the access to its storage. *)

val remove : string -> unit

val on_change : (unit -> unit) -> unit
(** Calls the function when another tab of the browser changes the storage. *)
