{ ... }:

let
  exec = builtins.getAttr "exec" builtins;

  hardwareConfiguration = /etc/nixos/hardware-configuration.nix;
in
{
  imports = [
    (
      if builtins.pathExists hardwareConfiguration then
        hardwareConfiguration
      else if builtins ? exec then
        exec [
          "nixos-generate-config"
          "--show-hardware-config"
        ]
      else
        throw ''
          hardware-configuration.nix is not present!
          generate it first with: `sudo nixos-generate-config`
          or run this script with the following argument: `--option allow-unsafe-native-code-during-evaluation true`
        ''
    )
  ];

  boot.loader.systemd-boot.enable = false;

  boot.loader.grub.enable = true;
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.device = "nodev";
  boot.loader.grub.configurationLimit = 10;

  boot.loader.efi.canTouchEfiVariables = true;

  boot.plymouth.enable = true;
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "splash"
    "udev.log_level=3"
  ];

  boot.supportedFilesystems = [ "ntfs" ];

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  hardware.bluetooth.enable = true;

  services.fwupd.enable = true;
}
