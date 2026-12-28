(** The times of two computations with the two compiled versions. The browser
    keeps them. *)

type computation = Picture | Formula

type t =
  { last : int  (** in milliseconds *)
  ; best : int  (** in milliseconds *)
  ; count : int  (** the number of measurements *)
  }

val measure : (unit -> 'a) -> 'a * int
(** The result of a function, and its time in milliseconds *)

val record : computation -> int -> unit
(** Records a time in milliseconds for the current version. *)

val get : Engine.t -> computation -> t option React.S.t
(** The times of a computation with a version, once it was measured *)

val complete : unit -> bool
(** Whether there is a time for each computation with each version *)

val forget : unit -> unit
(** Forgets the recorded times. *)
