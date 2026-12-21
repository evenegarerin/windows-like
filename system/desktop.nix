{ pkgs, ... }:

let
  # Soft blue gradient in the spirit of the Windows 11 lock screen.
  loginWallpaper = pkgs.runCommand "login-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick -size 2560x1440 radial-gradient:'#4cc2ff'-'#00205b' \
      -distort SRT '0.9 0' -blur 0x40 $out
  '';

  # Astronaut login theme with a Windows-11-like look, patched to log in as
  # soon as the password is correct (tried after a short pause in typing),
  # without pressing Enter.
  sddm-astronaut =
    (pkgs.sddm-astronaut.override {
      themeConfig = {
        # Layout: centered, blurred background, small Windows 11 corners.
        FormPosition = "center";
        HaveFormBackground = "false";
        PartialBlur = "false";
        FullBlur = "true";
        Blur = "1.0";
        BlurMax = "64";
        DimBackground = "0.15";
        DimBackgroundColor = "#000000";
        RoundCorners = "6";
        Background = "Backgrounds/windows11.png";
        CropBackground = "true";

        # Text: German clock and date, e.g. "Montag, 21. Dezember".
        Font = "Noto Sans";
        HourFormat = "HH:mm";
        DateFormat = "dddd, d. MMMM";

        # Colors: translucent white fields, Windows 11 blue accent.
        TimeTextColor = "#ffffff";
        DateTextColor = "#ffffff";
        HeaderTextColor = "#ffffff";
        LoginFieldBackgroundColor = "#ffffff";
        PasswordFieldBackgroundColor = "#ffffff";
        LoginFieldTextColor = "#ffffff";
        PasswordFieldTextColor = "#ffffff";
        PlaceholderTextColor = "#e0e0e0";
        UserIconColor = "#ffffff";
        PasswordIconColor = "#ffffff";
        LoginButtonTextColor = "#ffffff";
        LoginButtonBackgroundColor = "#0067c0";
        SystemButtonsIconsColor = "#ffffff";
        SessionButtonTextColor = "#ffffff";
        VirtualKeyboardButtonTextColor = "#ffffff";
        WarningColor = "#ffffff";
        DropdownTextColor = "#ffffff";
        DropdownBackgroundColor = "#202020";
        DropdownSelectedBackgroundColor = "#0067c0";
        HighlightTextColor = "#ffffff";
        HighlightBackgroundColor = "#0067c0";
        HighlightBorderColor = "#4cc2ff";
        HoverUserIconColor = "#4cc2ff";
        HoverPasswordIconColor = "#4cc2ff";
        HoverSystemButtonsIconsColor = "#4cc2ff";
        HoverSessionButtonTextColor = "#4cc2ff";
        HoverVirtualKeyboardButtonTextColor = "#4cc2ff";

        # Behavior: no login button (the password is tried while typing),
        # show "User 2" instead of "user2".
        HideLoginButton = "true";
        HideVirtualKeyboard = "true";
        UseRealName = "true";
        ForceLastUser = "true";
        PasswordFocus = "true";
      };
    }).overrideAttrs
      (old: {
        postInstall = (old.postInstall or "") + ''
          theme=$out/share/sddm/themes/sddm-astronaut-theme
          chmod -R u+w $theme/Components $theme/Backgrounds
          cp ${loginWallpaper} $theme/Backgrounds/windows11.png
          patch -d $theme -p1 < ${./sddm-astronaut-autologin.patch}
        '';
      });
in
{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    autoNumlock = true;
    theme = "sddm-astronaut-theme";
    extraPackages = [ sddm-astronaut ];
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
    hunspellDicts.de_DE
    git
    just
    sddm-astronaut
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
      "spellchecker.dictionary_path" = "${pkgs.hunspellDicts.de_DE}/share/hunspell";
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
