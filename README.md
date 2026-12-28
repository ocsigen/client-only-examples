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
| `09-ot-spinner` | Ocsigen Toolkit: `Ot.Spinner`, a placeholder while a Lwt thread computes the content |
| `10-ot-popup` | `Ot.Popup`: modal windows and questions |
| `11-ot-inputs` | `Ot.Toggle` and `Ot.Range`, widgets returning a React signal |
| `12-ot-pickers` | Date, time and colour pickers |
| `13-ot-carousel` | `Ot.Carousel`, with bullets and buttons |
| `14-ot-drawer-tip` | `Ot.Drawer` (side menu) and `Ot.Tip` (tooltip) |
| `15-ot-form` | `Ot.Form`: reactive inputs, checkbox, password |
| `16-ot-tongue` | `Ot.Tongue`, a panel sliding from a side of the screen |
| `17-eliom-extern` | Typed links, forms and requests to external services (`Eliom.Service.extern`) |
| `18-standalone-services` | An application with several pages: services created on the client (`Eliom.Standalone.Service`), links, forms, URLs and back button |
| `19-ot-pull-to-refresh` | `Ot.Pulltorefresh`: pull a list down to refresh it (touch screens) |
| `20-ot-picture-uploader` | `Ot.Picture_uploader`: choose, preview and crop a picture, with your own upload function |
| `21-ot-page-transition` | `Ot.Page_transition`: animation between the pages of an application |
| `22-drag` | An interaction made of several events: drag and drop with `Lwt_js_events` and `Lwt.pick` |
| `23-json` | Calling a JSON API: typed decoding with ppx_deriving_yojson, JSON body, headers, errors |
| `24-book-search` | A complete application: search in a public Web API, several pages, spinner, reactive reading list kept in the browser |

## Demo

`demo` is a web site made only of static files, published at
<https://ocsigen.org/client-only-examples/>. It shows most of these
features in a guided tour, in English and in French. Each page has something to
play with, and the code that does it. It also shows translations with
ocsigen-i18n, and the choice between JavaScript and WebAssembly at run time. It
needs the same libraries as the examples, including the unreleased version of
Eliom: see [Building](#building).

```sh
dune build
mkdir -p _build/log-demo
ocsigenserver -c demo/ocsigen.conf
```

then open <http://localhost:8080/>. All the URLs without a file must be
answered with `index.html`: `demo/ocsigen.conf` does it, and GitHub Pages does it
with `404.html`. If the site is not at the root of its server, give its path when
you build it:

```sh
DEMO_PATH=/my-site/ dune build --profile release
```

`dune test` checks that the compiler still answers what the site says (with OCaml
5.4 or later).

`.github/workflows/site.yml` builds everything for each pull request, and publishes
the demo when `main` changes.

## Building

```sh
opam pin add -n eliom git+https://github.com/ocsigen/eliom.git
opam pin add -n ocsigen-toolkit git+https://github.com/ocsigen/ocsigen-toolkit.git
opam install dune js_of_ocaml-compiler wasm_of_ocaml-compiler js_of_ocaml-ppx \
  js_of_ocaml-lwt js_of_ocaml-tyxml tyxml-ppx react reactiveData eliom \
  ocsigen-toolkit ocsigen-i18n yojson ppx_deriving_yojson ocamlfind
dune build
```

Each example is compiled both to JavaScript and to WebAssembly. In
`_build/default/examples/<example>/`, `index.html` loads the JavaScript
version and `wasm.html` the WebAssembly one. Use `--profile release` for
optimised, smaller files.

The examples using Eliom (08 and after, except 22) need its standalone mode, for pages
that no Eliom server sent, `Eliom.Standalone`, and requests with a JSON body
(for 23). They are not released yet: this is why Eliom is pinned to its `master`
branch. Ocsigen Toolkit is pinned too, for the latest fixes of its widgets with
WebAssembly.

The Ocsigen Toolkit examples need the style sheets of the Toolkit:
`examples/css/dune` copies them from the installed package, or from
`vendor/ocsigen-toolkit` (see below).

To build the examples against source checkouts of Eliom or Ocsigen Toolkit
(for example to test a change), link them in `vendor`:

```sh
mkdir -p vendor
ln -s /path/to/eliom vendor/eliom
ln -s /path/to/ocsigen-toolkit vendor/ocsigen-toolkit
```

## Running

The JavaScript versions can be opened directly from the file system (except
17, which loads a file). The WebAssembly versions must be served over HTTP,
for example with Ocsigen Server:

```sh
ocsigenserver --serve _build/default/examples --directory-listing
```

then open <http://localhost:8080/>.

Opened from the file system, examples 21 and 24 print errors in the console:
the browser does not let Eliom preload their style sheets. They work anyway.

In examples 18, 21 and 24, reloading the page of a service does not work with this
command: the Web server should answer the URLs of the services with
`index.html`.

The `id` attributes in the examples are there so that the examples can be
driven by automated browser tests.

## License

These examples are in the public domain ([Unlicense](LICENSE)): copy what you
need.

There are two exceptions in `demo`: the font Work Sans has its own licence
([OFL](demo/work-sans/OFL.txt)), and the pictures are the logo of Ocsigen.
