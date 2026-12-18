{ ... }:

{
  time.timeZone = "Europe/Berlin";

  i18n.defaultLocale = "de_DE.UTF-8";
  i18n.extraLocales = "all";

  services.xserver.xkb.layout = "de";
  console.useXkbConfig = true;
}
