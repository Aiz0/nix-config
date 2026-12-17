_: {
  flake.homeModules.niri = {
    config,
    lib,
    options,
    ...
  }: {
    xdg.configFile = lib.mkIf (options ? myHome.monitors) {
      "niri/monitors.kdl".text =
        lib.concatMapStringsSep "\n\n" (v: let
          mode = "${toString v.width}x${toString v.height}${
            lib.optionalString (v.refreshRate.value != null) "@${toString v.refreshRate.value}"
          }";
          lines =
            [
              "output \"${v.name.manufacturer} ${v.name.model} ${v.name.serial}\" {"
              "    transform \"normal\""
              "    position x=${toString v.position.x} y=${toString v.position.y}"
              "    mode \"${mode}\""
              "    scale ${v.scale}"
            ]
            ++ lib.optional v.refreshRate.variable.enabled
            "    variable-refresh-rate on-demand=${lib.boolToString v.refreshRate.variable.on-demand}"
            ++ lib.optional (!v.enabled) "    off"
            ++ lib.optional v.primary "    focus-at-startup"
            ++ ["}"];
        in
          lib.concatStringsSep "\n" lines)
        config.myHome.monitors
        + "\n";
    };
  };
}
