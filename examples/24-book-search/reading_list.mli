(** The books that the user wants to read, kept in the browser. *)

type item = {id : Open_library.id; title : string}

val items : item list React.S.t
val mem : Open_library.id -> bool React.S.t
val add : item -> unit
val remove : Open_library.id -> unit
