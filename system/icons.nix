{ pkgs, lib, ... }:

let
  # KDE icon name = Windows-style icon the theme already ships under another
  # (mostly GNOME) name.
  aliases = {
    "org.kde.dolphin" = "system-file-manager";
    kate = "accessories-text-editor";
    kwrite = "accessories-text-editor";
    gwenview = "eog";
    ark = "file-roller";
    plasmadiscover = "gnome-software";
    dragonplayer = "totem";
    kamoso = "cheese";
    skanpage = "scanner";
    "org.kde.kclock" = "org.gnome.clocks";
    "org.kde.kweather" = "org.gnome.Weather";
    kpat = "gnome-aisleriot";
    kmahjongg = "gnome-mahjongg";
    kmines = "gnome-mines";
    partitionmanager = "gnome-disks";
    kdf = "computer";
    kwikdisk = "drive-harddisk";
    cups = "printer";
    spectacle = "applets-screenshooter";
    kmail = "internet-mail";
    "org.kde.merkuro.mail" = "internet-mail";
    kontact = "evolution";
    "org.kde.merkuro.calendar" = "x-office-calendar";
    "org.kde.merkuro.contact" = "x-office-address-book";
    kdeconnect = "phone";
    hwinfo = "help-about";
    preferences-desktop-emoticons = "face-smile";
    kwalletmanager = "seahorse";
    kmenuedit = "alacarte";
  };

  # The windows10 theme, fixed up:
  # - it has no Inherits= line, so every icon it lacks (brightness, KDE
  #   Connect tray, ...) showed up blank; now it falls back to Breeze.
  # - KDE apps get the Windows-style icons listed above.
  windows10-icons = pkgs.runCommand "windows10-icons-fixed" { } ''
    src=${pkgs.windows10-icons}/share/icons/windows10
    theme=$out/share/icons/windows10
    mkdir -p $out/share/icons
    cp -rs $src $theme
    chmod -R u+w $theme

    rm $theme/index.theme
    sed '/^\[Icon Theme\]/a Inherits=breeze,hicolor' $src/index.theme > $theme/index.theme

    alias() {
      found=
      for f in $(find -L $src -name "$2.png" -o -name "$2.svg"); do
        rel=''${f#$src/}
        ln -sf "$f" "$theme/$(dirname $rel)/$1.''${f##*.}"
        found=1
      done
      [ -n "$found" ] || { echo "icon $2 not found in windows10 theme" >&2; exit 1; }
    }
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (to: from: "alias ${to} ${from}") aliases)}
  '';
in
{
  environment.systemPackages = [ windows10-icons ];
}
