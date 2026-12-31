open Highlight

let check code expected = assert (tokens code = expected)

let () =
  check "let* x = 1.5 in"
    [Keyword, "let*"; Other, " x = "; Number, "1.5"; Other, " "; Keyword, "in"];
  check "f ~a:Some_module.x"
    [Other, "f "; Label, "~a"; Other, ":"; Upper, "Some_module"; Other, ".x"];
  check {|"a \" (* b" (* a (* b *) "c" *) 'x' '\''|}
    [ String, {|"a \" (* b"|}
    ; Other, " "
    ; Comment, {|(* a (* b *) "c" *)|}
    ; Other, " "
    ; String, "'x'"
    ; Other, " "
    ; String, {|'\''|}
    ];
  check "[%i18n S.foo]"
    [Extension, "[%i18n"; Other, " "; Upper, "S"; Other, ".foo]"];
  (* A code that is cut *)
  check {|"abc|} [String, {|"abc|}];
  check "(* abc" [Comment, "(* abc"];
  check {|"a\|} [String, {|"a\|}];
  check "" []

(* Nothing is lost in the code that the site shows *)
let () =
  let check_file file =
    let code = In_channel.with_open_bin file In_channel.input_all in
    assert (String.concat "" (List.map snd (tokens code)) = code)
  in
  Array.iteri (fun i file -> if i > 0 then check_file file) Sys.argv
