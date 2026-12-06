{ pkgs, ... }:

{
  programs.vscodium = {
    enable = true;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      anthropic.claude-code
      jnoortheen.nix-ide
      nefrob.vscode-just-syntax
      myriad-dreamin.tinymist
    ];
    profiles.default.userSettings = {
      "telemetry.telemetryLevel" = "off";
      "workbench.enableExperiments" = false;
      "workbench.tree.indent" = 24;

      "terminal.integrated.shellIntegration.history" = 0;
      "security.workspace.trust.enabled" = false;

      "nix.enableLanguageServer" = true;
    };
  };
}