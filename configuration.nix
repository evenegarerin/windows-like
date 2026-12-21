{ ... }:
{
  imports = [
    ./system/hardware.nix
    ./system/desktop.nix
    ./system/locale.nix
    ./system/icons.nix
    ./system/firefox.nix
    ./system/users.nix
    ./system/vm.nix
  ];

  networking.hostName = "windows-like";
  networking.networkmanager.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11";
}
