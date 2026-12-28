(** Colors for OCaml code. It only finds the tokens: the code does not have to
    be complete, or correct. *)

type kind =
  | Keyword
  | Upper  (** module or constructor *)
  | Label
  | String
  | Number
  | Comment
  | Extension  (** [%name] *)
  | Other

val tokens : string -> (kind * string) list
(** The concatenation of the tokens is the code. *)
