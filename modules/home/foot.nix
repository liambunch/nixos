{ pkgs, ... }:

{
  home.packages = [ pkgs.ubuntu-sans-mono ];

  programs.foot = {
    enable = true;

    settings = {
      main = {
        font = "Ubuntu Sans Mono:size=11";
        pad = "8x8";
      };

      scrollback.lines = 10000;

      cursor = {
        style = "beam";
        blink = "yes";
      };

      bell.urgent = "yes";

      colors-dark = {
        background = "1e1e1e";
        foreground = "dddddd";

        selection-background = "285577";
        selection-foreground = "ffffff";

        regular0 = "000000"; # black
        regular1 = "cd3131"; # red
        regular2 = "0dbc79"; # green
        regular3 = "e5e510"; # yellow
        regular4 = "2472c8"; # blue
        regular5 = "bc3fbc"; # magenta
        regular6 = "11a8cd"; # cyan
        regular7 = "e5e5e5"; # white

        bright0 = "666666";
        bright1 = "f14c4c";
        bright2 = "23d18b";
        bright3 = "f5f543";
        bright4 = "3b8eea";
        bright5 = "d670d6";
        bright6 = "29b8db";
        bright7 = "ffffff";
      };
    };
  };
}
