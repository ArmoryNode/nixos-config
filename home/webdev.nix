{ config, lib, pkgs, ... }: let
  npmPrefix = "${config.xdg.dataHome}/npm";
in {
  home.packages = with pkgs; [
    # Node.js
    nodejs_latest

    # Deno
    deno

    # SASS
    dart-sass

    # Playwright browser binaries
    playwright-driver.browsers
  ];

  home.sessionVariables = {
    NPM_CONFIG_PREFIX = npmPrefix;
    PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
    PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
  };

  home.sessionPath = [ "${npmPrefix}/bin" ];

  home.activation.createNpmGlobalDirectory = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p ${lib.escapeShellArg "${npmPrefix}/lib"}
  '';
}