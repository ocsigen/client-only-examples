type kind =
  | Keyword
  | Upper
  | Label
  | String
  | Number
  | Comment
  | Extension
  | Other

let keywords =
  [ "and"; "as"; "begin"; "do"; "done"; "else"; "end"; "exception"; "for"; "fun"
  ; "function"; "if"; "in"; "include"; "let"; "match"; "module"; "mutable"
  ; "new"; "object"; "of"; "open"; "rec"; "sig"; "struct"; "then"; "to"; "try"
  ; "type"; "val"; "when"; "while"; "with" ]
[@@ocamlformat "disable"]

let is_digit c = c >= '0' && c <= '9'
let is_upper c = c >= 'A' && c <= 'Z'
let is_lower c = (c >= 'a' && c <= 'z') || c = '_'
let is_ident c = is_lower c || is_upper c || is_digit c || c = '\''

let tokens code =
  let length = String.length code in
  let is i f = i < length && f code.[i] in
  let is_char i c = is i (Char.equal c) in
  (* The end of the longest sequence of characters that satisfy [f] *)
  let rec skip f i = if is i f then skip f (i + 1) else i in
  let rec end_of_string i =
    if i >= length
    then length
    else
      match code.[i] with
      | '"' -> i + 1
      | '\\' -> end_of_string (i + 2)
      | _ -> end_of_string (i + 1)
  in
  let rec end_of_comment depth i =
    if i >= length
    then length
    else if is_char i '(' && is_char (i + 1) '*'
    then end_of_comment (depth + 1) (i + 2)
    else if is_char i '*' && is_char (i + 1) ')'
    then if depth = 1 then i + 2 else end_of_comment (depth - 1) (i + 2)
    else end_of_comment depth (i + 1)
  in
  let next i =
    match code.[i] with
    | '"' -> String, end_of_string (i + 1)
    | '(' when is_char (i + 1) '*' -> Comment, end_of_comment 1 (i + 2)
    | '\'' when is_char (i + 1) '\\' ->
        String, 1 + skip (fun c -> c <> '\'') (i + 3)
    | '\'' when is_char (i + 2) '\'' -> String, i + 3
    | ('~' | '?') when is (i + 1) is_lower -> Label, skip is_ident (i + 1)
    | '[' when is_char (i + 1) '%' ->
        Extension, skip (fun c -> is_ident c || c = '.') (i + 2)
    | c when is_digit c -> Number, skip (fun c -> is_ident c || c = '.') i
    | c when is_upper c -> Upper, skip is_ident i
    | c when is_lower c ->
        let stop = skip is_ident i in
        let word = String.sub code i (stop - i) in
        if List.mem word keywords
        then
          (* let*, and+ *)
          ( Keyword
          , if is_char stop '*' || is_char stop '+' then stop + 1 else stop )
        else Other, stop
    | _ -> Other, i + 1
  in
  let rec loop i acc =
    if i >= length
    then List.rev acc
    else
      let kind, stop = next i in
      let stop = min stop length in
      let text = String.sub code i (stop - i) in
      match kind, acc with
      | Other, (Other, previous) :: acc ->
          loop stop ((Other, previous ^ text) :: acc)
      | _ -> loop stop ((kind, text) :: acc)
  in
  loop 0 []
