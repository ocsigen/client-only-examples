(* The pages of the site. A page is a service: a path, and typed parameters. *)

module Service = Eliom.Standalone.Service

let page path =
  Service.create ~path:(Eliom.Service.Path [path])
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let home = page ""
let stops = List.map (fun stop -> stop, page (Stop.to_string stop)) Stop.all
let stop stop = List.assoc stop stops
