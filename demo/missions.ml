let load () =
  let names =
    String.split_on_char ',' (Option.value (Storage.get "missions") ~default:"")
  in
  List.filter (fun stop -> List.mem (Stop.to_string stop) names) Stop.all

let accomplished, set = React.S.create (load ())
let () = Storage.on_change (fun () -> set (load ()))

let update l =
  set l;
  Storage.set "missions" (String.concat "," (List.map Stop.to_string l))

let is_done stop = React.S.map (List.mem stop) accomplished

let first_left =
  React.S.map
    (fun l -> List.find_opt (fun stop -> not (List.mem stop l)) Stop.all)
    accomplished

let congratulate = ref ignore
let on_all_done f = congratulate := f

let complete stop =
  let l = React.S.value accomplished in
  if not (List.mem stop l)
  then (
    update (stop :: l);
    if React.S.value first_left = None then !congratulate ()
  )

let reset () = update []
