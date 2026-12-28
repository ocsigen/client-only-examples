(** The language of the site *)

val init : unit -> unit
(** Chooses the language of the last visit, or the one of the browser. *)

val other : unit -> I18n.t
(** The language that is not the current one *)

val change : unit -> unit Lwt.t
(** Goes to the other language, and displays the current page again. *)
