(* The start of the program: the function that computes each page, then the
   display of the first one *)

open Eliom.Registration

let () =
  Html.register ~service:Site.home (fun () () -> Lwt.return (Home.page ()));
  List.iter
    (fun (stop, service) ->
      Html.register ~service (fun () () -> Lwt.return (Demos.page stop))
    )
    Site.stops;
  Html.register ~service:Books.search (fun query () ->
      Lwt.return (Demos.search_page query)
  );
  Postcard.register ~page:Demos.postcard_page

let () =
  Random.self_init ();
  Language.init ();
  Font.init ();
  Demos.init ();
  Lwt.async (fun () ->
      let open Lwt.Syntax in
      (* Displays the page of the current URL *)
      let+ () = Eliom.Standalone.start ~default:Site.home in
      Transition.install (); Navigation.init ()
  )
