{ pkgs, ... }:

let
  amo = slug: "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";

  locked = value: {
    Value = value;
    Status = "locked";
  };
in
{
  programs.firefox = {
    enable = true;
    languagePacks = [
      "de"
      "en-US"
    ];

    # Defaults the user may change.
    preferencesStatus = "default";
    preferences = {
      "intl.locale.requested" = "";
      "intl.regional_prefs.use_os_locales" = true;
      "spellchecker.dictionary_path" = "${pkgs.hunspellDicts.de_DE}/share/hunspell";
    };

    # Enterprise policies (policies.json); the user cannot change these.
    # Check them in Firefox under about:policies.
    policies = {
      # ---- Extensions: only the ones listed here ---------------------------
      ExtensionSettings = {
        "*" = {
          installation_mode = "blocked";
          blocked_install_message = "Erweiterungen werden zentral verwaltet und können nicht selbst installiert werden.";
        };
        # uBlock Origin: blocks ads, trackers and known malware/scam sites.
        "uBlock0@raymondhill.net" = {
          installation_mode = "force_installed";
          install_url = amo "ublock-origin";
          private_browsing = true;
        };
      };
      ExtensionUpdate = true;

      # uBlock Origin filter lists: defaults plus malware and German lists.
      "3rdparty".Extensions."uBlock0@raymondhill.net".toOverwrite.filterLists = [
        "user-filters"
        "ublock-filters"
        "ublock-badware" # scam / malware sites
        "ublock-privacy"
        "ublock-quick-fixes"
        "ublock-unbreak"
        "easylist"
        "easyprivacy"
        "urlhaus-1" # Online Malicious URL Blocklist
        "plowe-0" # Peter Lowe's ad and tracking server list
        "DEU-0" # EasyList Germany
        "fanboy-cookiemonster" # hide cookie banners
        "ublock-cookies-easylist"
      ];

      # ---- Malware, phishing and dangerous downloads -----------------------
      Preferences = {
        "browser.safebrowsing.malware.enabled" = locked true;
        "browser.safebrowsing.phishing.enabled" = locked true;
        "browser.safebrowsing.downloads.enabled" = locked true;
        "browser.safebrowsing.downloads.remote.block_potentially_unwanted" = locked true;
        "browser.safebrowsing.downloads.remote.block_uncommon" = locked true;
        # Show punycode for look-alike domains (e.g. "аpple.com" with Cyrillic а).
        "network.IDN_show_punycode" = locked true;
        # No sponsored suggestions in the address bar.
        "browser.urlbar.suggest.quicksuggest.sponsored" = locked false;
        # Home page: no weather widget, two rows of shortcuts.
        "browser.newtabpage.activity-stream.showWeather" = locked false;
        "browser.newtabpage.activity-stream.topSitesRows" = locked 2;
      };

      HttpsOnlyMode = "force_enabled";

      EnableTrackingProtection = {
        Value = true;
        Locked = true;
        Cryptomining = true;
        Fingerprinting = true;
        EmailTracking = true;
      };

      # ---- Annoyances that scam sites abuse --------------------------------
      PopupBlocking = {
        Default = true;
        Locked = true;
      };
      # "Allow notifications?" spam is a common scam / fake virus warning route.
      Permissions = {
        Notifications = {
          BlockNewRequests = true;
          Locked = true;
        };
        Autoplay = {
          Default = "block-audio-video";
          Locked = true;
        };
      };

      # ---- No ads, recommendations or nagging from Firefox itself ----------
      # Home / new tab page: only the search field and the shortcuts.
      FirefoxHome = {
        Search = true;
        TopSites = true;
        SponsoredTopSites = false;
        Highlights = false;
        Pocket = false;
        Stories = false;
        SponsoredPocket = false;
        SponsoredStories = false;
        Snippets = false;
        Locked = true;
      };
      FirefoxSuggest = {
        SponsoredSuggestions = false;
        ImproveSuggest = false;
        Locked = true;
      };
      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        MoreFromMozilla = false;
        SkipOnboarding = true;
        Locked = true;
      };
      DisablePocket = true;
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DontCheckDefaultBrowser = true;
    };
  };
}
