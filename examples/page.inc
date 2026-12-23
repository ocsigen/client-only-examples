; Shared rules for each example: [index.html] loads the JavaScript build,
; [wasm.html] (generated) loads the WebAssembly build.

(rule
 (with-stdout-to
  wasm.html
  (run sed "s/main\\.bc\\.js/main.bc.wasm.js/" %{dep:index.html})))

(alias
 (name default)
 (deps index.html wasm.html main.bc.js main.bc.wasm.js))
