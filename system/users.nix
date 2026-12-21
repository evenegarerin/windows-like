{ inputs, lib, ... }:

let
  users = {
    user = "User";
    user2 = "User 2";
  };
in
{
  users.users = lib.mapAttrs (_: description: {
    isNormalUser = true;
    inherit description;
    initialPassword = "password";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  }) users;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "backup";

    users = lib.mapAttrs (_: _: {
      home.stateVersion = "26.11";
      imports = [ ../home.nix ];
    }) users;
  };
}
