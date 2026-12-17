{ pkgs, config, ... }: let
  dotnet = with pkgs.dotnetCorePackages; combinePackages [
    sdk_10_0-bin
    sdk_11_0-bin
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
