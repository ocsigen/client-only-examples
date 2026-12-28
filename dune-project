(lang dune 3.17)

(name client_only_examples)

(generate_opam_files false)

(license Unlicense)

(package
 (name client_only_examples)
 (synopsis "Client-side only web programming in OCaml with Ocsigen")
 (allow_empty)
 (depends
  (ocaml (>= 4.14))
  (dune (>= 3.17))
  (js_of_ocaml-compiler (>= 6.5))
  (wasm_of_ocaml-compiler (>= 6.5))
  js_of_ocaml-ppx
  js_of_ocaml-lwt
  (js_of_ocaml-tyxml (>= 6.5))
  (tyxml (>= 5.0))
  tyxml-ppx
  react
  reactiveData
  lwt
  (eliom (>= 13.0))
  (ocsigen-toolkit (>= 5.0))
  yojson
  ppx_deriving_yojson
  ocsigen-i18n
  ocamlfind))
