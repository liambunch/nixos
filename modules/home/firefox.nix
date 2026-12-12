{ pkgs, ... }:

let
  amo = slug: area: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "force_installed";
    default_area = area;
  };

  extensionUuids = {
    "ponytab@rxliuli.com" = "6746775e-f218-487b-b557-6dc997752094";
    "uBlock0@raymondhill.net" = "33103821-ca97-491b-a601-f528ca750dff";
    "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "c93f1382-c5b4-44e2-b785-a8193c77f107"; # Bitwarden
    "firefox@tampermonkey.net" = "1b71c9c2-2c25-4426-bb30-dcecded4d9d1";
    "myallychou@gmail.com" = "4537d4f4-afa1-4e30-9e4d-ff16dff60d2b"; # Unhook
    "${twilightTheme}" = "82cba958-4cb4-45e1-95aa-c3d2d50971a2";
  };

  twilightTheme = "{fdbc6337-9ef4-4a8d-bce9-c6d8d16b2770}";

  bitwardenProxy = pkgs.writeShellScript "bitwarden-desktop-proxy" ''
    exec ${pkgs.flatpak}/bin/flatpak run \
      --command=/app/Bitwarden/desktop_proxy com.bitwarden.desktop "$@"
  '';
  bitwardenNativeHost = pkgs.writeTextDir
    "lib/mozilla/native-messaging-hosts/com.8bit.bitwarden.json"
    (builtins.toJSON {
      name = "com.8bit.bitwarden";
      description = "Bitwarden desktop <-> browser bridge";
      path = "${bitwardenProxy}";
      type = "stdio";
      allowed_extensions = [ "{446900e4-71c2-419f-a6a7-df9c091e268b}" ];
    });
in
{
  programs.firefox = {
    enable = true;

    nativeMessagingHosts = [ bitwardenNativeHost ];

    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableFirefoxAccounts = true;
      DontCheckDefaultBrowser = true;
      NoDefaultBookmarks = true;

      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;

      DNSOverHTTPS = {
        Enabled = false;
        Locked = false;
      };

      FirefoxSuggest = {
        WebSuggestions = false;
        SponsoredSuggestions = false;
        ImproveSuggest = false;
        Locked = false;
      };

      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        UrlbarInterventions = false;
        SkipOnboarding = true;
        MoreFromMozilla = false;
        Locked = false;
      };

      Preferences = {
        "browser.settings-redesign.enabled" = {
          Value = false;
          Status = "locked";
        };
      };

      ExtensionSettings = {
        "uBlock0@raymondhill.net" = amo "ublock-origin" "navbar";
        "ponytab@rxliuli.com" = amo "ponytab" "menupanel";
        "firefox@tampermonkey.net" = amo "tampermonkey" "menupanel";
        "myallychou@gmail.com" = amo "youtube-recommended-videos" "menupanel"; # Unhook
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = amo "bitwarden-password-manager" "navbar";
        ${twilightTheme} = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/mlp-fim-twilight-s-329655-1/latest.xpi";
          installation_mode = "force_installed";
        };
      };
    };

    profiles.default = {
      id = 0;
      isDefault = true;

      settings = {
        "extensions.webextensions.uuids" = builtins.toJSON extensionUuids;
        "extensions.activeThemeID" = twilightTheme;
        "browser.startup.homepage" =
          "moz-extension://${extensionUuids."ponytab@rxliuli.com"}/newtab.html";
        "browser.aboutConfig.showWarning" = false;
        "browser.shell.checkDefaultBrowser" = false;
        "media.ffmpeg.vaapi.enabled" = true;

        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
        "browser.urlbar.suggest.trending" = false;

        "browser.contentblocking.category" = "strict";
        "privacy.globalprivacycontrol.enabled" = true;
        "dom.security.https_only_mode" = true;
        "extensions.formautofill.addresses.enabled" = false;
        "extensions.formautofill.creditCards.enabled" = false;
      };

      search = {
        force = true;
        default = "ddg";
        privateDefault = "ddg";
        order = [ "ddg" "nix-packages" "nixos-options" "home-manager" "nixos-wiki" "github" ];

        engines = {
          nix-packages = {
            name = "Nix Packages";
            urls = [{ template = "https://search.nixos.org/packages?channel=unstable&query={searchTerms}"; }];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = [ "@np" ];
          };

          nixos-options = {
            name = "NixOS Options";
            urls = [{ template = "https://search.nixos.org/options?channel=unstable&query={searchTerms}"; }];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = [ "@no" ];
          };

          home-manager = {
            name = "Home Manager Options";
            urls = [{ template = "https://home-manager-options.extranix.com/?query={searchTerms}&release=master"; }];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = [ "@hm" ];
          };

          nixos-wiki = {
            name = "NixOS Wiki";
            urls = [{ template = "https://wiki.nixos.org/w/index.php?search={searchTerms}"; }];
            iconMapObj."16" = "https://wiki.nixos.org/favicon.ico";
            definedAliases = [ "@nw" ];
          };

          github = {
            name = "GitHub";
            urls = [{ template = "https://github.com/search?q={searchTerms}&type=repositories"; }];
            iconMapObj."16" = "https://github.com/favicon.ico";
            definedAliases = [ "@gh" ];
          };

          bing.metaData.hidden = true;
          "ebay-au".metaData.hidden = true;
          "amazondotcom-us".metaData.hidden = true;
          google.metaData.hidden = true;
          perplexity.metaData.hidden = true;
        };
      };
    };
  };
}
