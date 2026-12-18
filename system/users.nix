{ inputs, ... }:

{
  users.users.user = {
    isNormalUser = true;
    description = "User";
    initialPassword = "password";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "backup";

    users.user = {
      home.stateVersion = "26.11";
      imports = [ ../home.nix ];
    };
  };
}
