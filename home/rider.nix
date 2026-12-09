{ pkgs, inputs, ... }: let
  plugins = inputs.nix-jetbrains-plugins.lib.pluginsForIde pkgs pkgs.jetbrains.rider [
    "com.github.copilot"
    "com.anthropic.code.plugin"
    "com.nasller.CodeGlancePro"
    "com.intellij.resharper.HeapAllocationsViewer"
    "IdeaVIM"
    "com.intellij.ml.llm"
    "me.rafaelldi.aspire"
  ];
  copilot = plugins."com.github.copilot".overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      install -m644 ${pkgs.writeText "copilot-sdk-package.json" (builtins.toJSON {
        type = "module";
      })} "$out/copilot-agent/dist/node_modules/@github/copilot/sdk/package.json"
    '';
  });
in {
  home.packages = [
    (pkgs.jetbrains.plugins.addPlugins pkgs.jetbrains.rider
      (builtins.attrValues (plugins // {
        "com.github.copilot" = copilot;
      })))
  ];
}
