{ config, pkgs, ... }: {
  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Timezone
  time.timeZone = "America/Los_Angeles";

  # Select internationalization properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Setup locale settings
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable nh
  programs.nh = {
    enable = true;
    clean.enable = true;
  };

  # Rider 2026.2.x is flagged for CVE-2026-111497 / CVE-2026-114938 (bundled .NET runtime).
  # Remove once nixpkgs ships 2026.3 (https://github.com/NixOS/nixpkgs/pull/593357).
  # Pinned to the exact version so a new Rider release isn't silently permitted.
  nixpkgs.config.permittedInsecurePackages = [
    "rider-2026.2.4"
    "rider-with-plugins-2026.2.4"
  ];

  # Run unpatched binaries (VS Code Server, .NET global tools, etc.)
  # .NET needs ICU for globalization and krb5 for System.Net.Security.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      icu
      krb5
    ];
  };

  # Put common configuration options here

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?
}
