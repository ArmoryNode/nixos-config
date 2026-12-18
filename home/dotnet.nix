{ pkgs, config, ... }: let
  # The .NET 11 SDK ships `dotnet dev-certs` as a native AOT tool. Nixpkgs only patches DT_NEEDED
  # deps into its rpath, so it fails with "No usable version of libssl was found".
  sdk_11_0 = pkgs.dotnetCorePackages.sdk_11_0-bin.unwrapped.overrideAttrs (old: {
    postFixup = (old.postFixup or "") + ''
      find $out -name libaspnetcoretools.so -exec \
        ${pkgs.patchelf}/bin/patchelf --add-rpath ${pkgs.lib.getLib pkgs.openssl}/lib {} \;
    '';
  });

  dotnet = pkgs.dotnetCorePackages.combinePackages [
    pkgs.dotnetCorePackages.sdk_10_0-bin
    sdk_11_0
  ];
in {
  # Install necessary packages
  home.packages = with pkgs; [
    dotnet
    fsautocomplete
    powershell
  ];

  home.sessionVariables = {
    DOTNET_ROOT = "${dotnet}/share/dotnet";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DOTNET_NOLOGO = "1";
  };
  home.sessionPath = [ "${config.home.homeDirectory}/.dotnet/tools" ];

  home.file.".nuget/plugins/netcore/CredentialProvider.Microsoft".source =
    "${pkgs.azure-artifacts-credprovider}/lib/azure-artifacts-credprovider";
}
