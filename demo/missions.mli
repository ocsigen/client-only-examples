(** The missions accomplished by the visitor, kept in the browser *)

val accomplished : Stop.t list React.S.t
val is_done : Stop.t -> bool React.S.t

val first_left : Stop.t option React.S.t
(** The first stop whose mission is not done *)

val complete : Stop.t -> unit
(** When it is the last one, congratulates the visitor. *)

val on_all_done : (unit -> unit) -> unit
(** The function that congratulates *)

val reset : unit -> unit
