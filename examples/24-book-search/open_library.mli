(** The books of {{:https://openlibrary.org/developers/api}Open Library}, a
    public Web API. *)

type id = string

type book =
  { id : id
  ; title : string
  ; authors : string list
  ; year : int option
  ; cover : Eliom.Content.Html.uri option
  }

exception Unexpected_answer of string

val search : string -> book list Lwt.t
(** The first books found. The query has at least 3 characters. *)

val find : id -> book option Lwt.t

val description : id -> string option Lwt.t
(** [None] also if the request fails: the other data of the book are enough. *)
