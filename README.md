# Client-side only web programming in OCaml

Small examples of web applications written entirely in OCaml and running in
the browser, with no OCaml server: the pages are static files that any web
server (or a CDN) can host. They use the libraries of the Ocsigen project:
Js_of_ocaml (or Wasm_of_ocaml), TyXML, React and ReactiveData, and Eliom's
client-side library.

Each example adds one feature to the previous ones:

| Example | Feature |
|---|---|
| `01-hello` | Static HTML with the TyXML combinators (`Tyxml_js.Html`) |
| `02-ppx` | The same page written in HTML syntax with the TyXML ppx |
| `03-events` | Event handlers as attributes (`a_onclick`) |
| `04-lwt-events` | Events as Lwt threads (`Lwt_js_events`) |
| `05-svg` | Typed SVG |
| `06-react` | Reactive text and attributes with React signals (`Tyxml_js.R`) |
| `07-rlist` | Reactive lists with `ReactiveData.RList` |
| `08-eliom-content` | Eliom's client-side HTML (`D` nodes, `Manip`) without an Eliom server |

## Building

```sh
opam install dune js_of_ocaml-compiler wasm_of_ocaml-compiler js_of_ocaml-ppx \
  js_of_ocaml-lwt js_of_ocaml-tyxml tyxml-ppx react reactiveData eliom
dune build
```

Each example is compiled both to JavaScript and to WebAssembly. In
`_build/default/examples/<example>/`, `index.html` loads the JavaScript
version and `wasm.html` the WebAssembly one. Use `--profile release` for
optimised, smaller files.

## Running

The JavaScript versions of examples 01 to 07 can be opened directly from the
file system. The WebAssembly versions, and example 08 (Eliom needs an HTTP
origin), must be served over HTTP, for example with Ocsigen Server:

```sh
ocsigenserver --serve _build/default/examples --directory-listing
```

then open <http://localhost:8080/>.

The `id` attributes in the examples are there so that the examples can be
driven by automated browser tests.
