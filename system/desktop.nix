{ pkgs, ... }:

{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    autoNumlock = true;
  };

  services.desktopManager.plasma6.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    khelpcenter
  ];

  environment.systemPackages = with pkgs; [
    kdePackages.kcalc
    kdePackages.discover
    kdePackages.kclock
    kdePackages.kweather
    kdePackages.kamoso
    kdePackages.skanpage
    kdePackages.dragon
    kdePackages.kfind
    kdePackages.kpat
    kdePackages.kmahjongg
    kdePackages.kmines
    kdePackages.plasma-disks
    kdePackages.kdf
    onlyoffice-desktopeditors
    windows10-icons
    klassy
  ];

  programs.firefox = {
    enable = true;
    languagePacks = [
      "de"
      "en-US"
    ];
    preferencesStatus = "default";
    preferences = {
      "intl.locale.requested" = "";
      "intl.regional_prefs.use_os_locales" = true;
    };
  };

  programs.partition-manager.enable = true;
  programs.kdeconnect.enable = true;

  services.flatpak.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  fonts.packages = with pkgs; [
    corefonts
    vista-fonts
    liberation_ttf
    noto-fonts
    noto-fonts-color-emoji
  ];
}
