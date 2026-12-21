{ ... }:

{
  time.timeZone = "Europe/Berlin";

  i18n.defaultLocale = "de_DE.UTF-8";
  i18n.extraLocales = [ "en_US.UTF-8/UTF-8" ];

  services.xserver.xkb.layout = "de";
  console.useXkbConfig = true;
}
