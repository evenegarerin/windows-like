{ pkgs, lib, ... }:

let
  rename = pkg: id: en: de: {
    name = "applications/${id}.desktop";
    value.source = pkgs.runCommand "${id}.desktop" { } ''
      ${pkgs.gawk}/bin/awk -v en=${lib.escapeShellArg en} -v de=${lib.escapeShellArg de} '
        /^\[/ { main = ($0 == "[Desktop Entry]") }
        main && /^Name(\[[^]]*\])?=/ { next }
        { print }
        $0 == "[Desktop Entry]" { print "Name=" en; print "Name[de]=" de }
      ' ${pkg}/share/applications/${id}.desktop > $out
    '';
  };
in
{
  xdg.dataFile = builtins.listToAttrs (
    with pkgs.kdePackages;
    [
      (rename dolphin "org.kde.dolphin" "File Explorer" "Datei-Explorer")
      (rename systemsettings "systemsettings" "Settings" "Einstellungen")
      (rename plasma-systemmonitor "org.kde.plasma-systemmonitor" "Task Manager" "Task-Manager")
      (rename konsole "org.kde.konsole" "Terminal" "Terminal")
      (rename kate "org.kde.kwrite" "Notepad" "Editor")
      (rename spectacle "org.kde.spectacle" "Snipping Tool" "Snipping Tool")
      (rename discover "org.kde.discover" "Store" "Store")
      (rename kcalc "org.kde.kcalc" "Calculator" "Rechner")
      (rename gwenview "org.kde.gwenview" "Photos" "Fotos")
      (rename okular "org.kde.okular" "Document Viewer" "Dokumentanzeige")
      (rename partitionmanager "org.kde.partitionmanager" "Disk Management" "Datenträgerverwaltung")
      (rename kdeconnect-kde "org.kde.kdeconnect.app" "Phone Link" "Smartphone-Link")
      (rename kclock "org.kde.kclock" "Clock" "Uhr")
      (rename kweather "org.kde.kweather" "Weather" "Wetter")
      (rename kamoso "org.kde.kamoso" "Camera" "Kamera")
      (rename skanpage "org.kde.skanpage" "Scan" "Scannen")
      (rename dragon "org.kde.dragonplayer" "Movies & TV" "Filme & TV")
      (rename kfind "org.kde.kfind" "File Search" "Dateisuche")
      (rename kpat "org.kde.kpat" "Solitaire" "Solitär")
      (rename kmahjongg "org.kde.kmahjongg" "Mahjong" "Mahjong")
      (rename kmines "org.kde.kmines" "Minesweeper" "Minesweeper")
      (rename kdf "org.kde.kdf" "This PC" "Dieser PC")
    ]
  );

  xdg.desktopEntries =
    let
      office = name: icon: {
        inherit name icon;
        exec = "onlyoffice-desktopeditors %U";
        categories = [ "Office" ];
        settings.StartupWMClass = "DesktopEditors";
      };
    in
    {
      word = office "Word" "libreoffice-writer";
      excel = office "Excel" "libreoffice-calc";
      powerpoint = office "PowerPoint" "libreoffice-impress";
    };

  programs.plasma = {
    enable = true;

    workspace = {
      clickItemTo = "select";
      iconTheme = "windows10";
      windowDecorations = {
        library = "org.kde.klassy";
        theme = "Klassy";
      };
    };

    input.keyboard.numlockOnStartup = "on";

    kwin.titlebarButtons = {
      left = [ ];
      right = [
        "minimize"
        "maximize"
        "close"
      ];
    };

    panels = [
      {
        location = "bottom";
        height = 48;
        floating = false;
        widgets = [
          # Two expanding spacers center Start + taskbar icons, like Windows 11.
          { panelSpacer.expanding = true; }
          {
            kickoff = {
              icon = "start-here";
              favoritesDisplayMode = "grid";
              applicationsDisplayMode = "list";
              sortAlphabetically = true;
              compactDisplayStyle = true;
              showActionButtonCaptions = false;
              # Power buttons like Windows 11: sleep, restart, shut down.
              # Set as a real list: plasma-manager's showButtonsFor writes
              # an escaped string that Plasma reads as broken action names.
              settings.General = {
                primaryActions = 2;
                systemFavorites = [
                  "suspend"
                  "reboot"
                  "shutdown"
                ];
              };
            };
          }
          {
            iconTasks = {
              launchers = [
                "applications:firefox.desktop"
                "applications:org.kde.dolphin.desktop"
                "applications:org.kde.konsole.desktop"
                "applications:systemsettings.desktop"
              ];
              appearance = {
                fill = false;
                iconSpacing = "medium";
                showTooltips = true;
                highlightWindows = true;
                indicateAudioStreams = true;
              };
              behavior = {
                grouping.method = "byProgramName";
                grouping.clickAction = "showTooltips";
                minimizeActiveTaskOnClick = true;
              };
            };
          }
          { panelSpacer.expanding = true; }
          "org.kde.plasma.systemtray"
          {
            digitalClock = {
              date = {
                enable = true;
                format = "shortDate";
                position = "belowTime";
              };
              time.showSeconds = "never";
            };
          }
          "org.kde.plasma.showdesktop"
        ];
      }
    ];

    shortcuts = {
      "services/org.kde.dolphin.desktop"._launch = "Meta+E";
      "services/org.kde.krunner.desktop"._launch = [
        "Alt+Space"
        "Meta+R"
      ];
      "services/org.kde.plasma-systemmonitor.desktop"._launch = "Ctrl+Shift+Esc";
      "services/systemsettings.desktop"._launch = "Meta+I";
      "services/org.kde.spectacle.desktop".RectangularRegionScreenShot = "Meta+Shift+S";
    };

    configFile = {
      kwinrc.TabBox.LayoutName = "thumbnail_grid";
      kwinrc."Effect-overview".BorderActivate = 9;
      kwinrc."org.kde.kdecoration2".BorderSize = "None";
    }
    // import ./klassy.nix;
  };
}
