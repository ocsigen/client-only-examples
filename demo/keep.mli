val forever : _ React.E.t -> unit
(** React only has weak references to the events that depend on another one: an
    event that only has effects must be kept somewhere. *)
