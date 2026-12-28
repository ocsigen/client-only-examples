(* [Theme.follow_hue s]: from now on, the hue of the site is the signal [s] *)
let demo () =
  let picker, color =
    Ot.Color_picker.make ~hsv:(React.S.value Theme.hue, 0.8, 0.8) ()
  in
  Theme.follow_hue (React.S.map (fun (hue, _, _) -> hue) color);
  let toggle, dark =
    Ot.Toggle.make ~init_up:(React.S.value Theme.dark)
      ~up_txt:[%i18n S.color_dark] ~down_txt:[%i18n S.color_light] ()
  in
  Theme.follow_dark dark; [picker; toggle]
