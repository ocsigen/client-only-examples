(** The stops of the tour *)

type t =
  | Html
  | Events
  | Drawing
  | Reactive
  | Widgets
  | Services
  | Books
  | Languages
  | Wasm

val all : t list
val number : t -> int
val next : t -> t option
val previous : t -> t option

val to_string : t -> string
(** The path of its page *)

(** {2 Texts, in the current language} *)

val title : t -> string
val teaser : t -> string
val lead : t -> string
val mission : t -> string

(** {2 To go further} *)

val guide : t -> string
(** URL of the documentation *)

val example : t -> string option
(** URL of a smaller program *)
