(** The changes of page *)

val init : unit -> unit
(** To call once, when the first page is displayed: its URL can have changed. *)

val button : unit -> [> `Button] Eliom.Content.Html.elt
(** Opens one of the other stops *)

val demo : unit -> Html_types.div_content Eliom.Content.Html.elt list
