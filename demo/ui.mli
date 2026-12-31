(** Elements used in several pages *)

open Eliom.Content.Html

val rich : string -> [> `PCDATA | `Code] elt list
(** A text where [`x`] is code *)

val code : string -> [> `Pre] elt
(** OCaml code, with colors *)

val plain : string -> [> `Pre] elt
(** Any other text to display as it is *)

val uri : string -> uri
(** The URL of a file of the site *)

val external_link : string -> string -> [> `A of [> `PCDATA]] elt
(** [external_link url text] *)

val popup : Html_types.div_content elt list -> unit

val how : string -> [> `H3 | `P] elt list
(** How a demo works, in a few sentences. See {!rich}. *)

val demo :
     title:string
  -> help:string
  -> how:string
  -> files:(string * string) list
  -> Html_types.div_content elt list
  -> [> `Section] elt
(** Something to play with and, beside it, how it works and its files (names
    and contents) *)
