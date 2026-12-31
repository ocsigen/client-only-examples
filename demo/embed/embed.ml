let identifier name =
  String.map
    (fun c -> if c = '.' || c = '-' then '_' else c)
    (String.lowercase_ascii name)

let () =
  Array.iteri
    (fun i file ->
      if i > 0
      then
        let content = In_channel.with_open_bin file In_channel.input_all in
        let name = Filename.basename file in
        Printf.printf "let %s = %S, %S\n\n" (identifier name) name
          (String.trim content)
    )
    Sys.argv
