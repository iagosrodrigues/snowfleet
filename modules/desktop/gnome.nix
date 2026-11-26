_: {
  flake.modules.nixos.gnome =
    { pkgs, ... }:
    let
      clipboardIndicator = pkgs.gnomeExtensions.clipboard-indicator.overrideAttrs {
        version = "74";
        src = pkgs.fetchzip {
          url = "https://extensions.gnome.org/extension-data/clipboard-indicatortudmotu.com.v74.shell-extension.zip";
          hash = "sha256-mdhWlN4ATRZvw6Kmr10x956nOJANwD+kttM2qajTWUU=";
          stripRoot = false;
        };
      };
    in
    {
      services.desktopManager.gnome.enable = true;
      services.gnome.gnome-keyring.enable = true;

      environment.gnome.excludePackages = with pkgs; [
        decibels
        epiphany
        geary
        gnome-connections
        gnome-console
        gnome-contacts
        gnome-logs
        gnome-maps
        gnome-music
        gnome-terminal
        gnome-tour
        gnome-user-docs
        gnome-user-share
        showtime
        simple-scan
        totem
        yelp
      ];

      environment.systemPackages = with pkgs; [
        clipboardIndicator
        gnomeExtensions.appindicator
        gnomeExtensions.astra-monitor
        gnomeExtensions.bluetooth-battery-meter
        gnomeExtensions.dash-to-panel
        gnomeExtensions.simpleweather
        gnomeExtensions.user-themes
        gnome-extension-manager
        gnome-tweaks
        nautilus
        resources
      ];
    };

  flake.modules.homeManager.gnome =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      dconf.settings = {
        "org/gnome/shell" = {
          disable-user-extensions = false;
          enabled-extensions = map (extension: extension.extensionUuid) (
            with pkgs.gnomeExtensions;
            [
              bluetooth-battery-meter
              appindicator
              clipboard-indicator
              dash-to-panel
              astra-monitor
              user-themes
            ]
          );
          favorite-apps = [
            "brave-browser.desktop"
            "com.mitchellh.ghostty.desktop"
            "dev.zed.Zed.desktop"
            "org.telegram.desktop.desktop"
            "steam.desktop"
            "org.gnome.Nautilus.desktop"
          ];
        };

        "org/gnome/desktop/wm/preferences" = {
          button-layout = "appmenu:minimize,maximize,close";
        };

        "org/gnome/desktop/input-sources" = {
          sources = [
            (lib.gvariant.mkTuple [
              "xkb"
              "us+alt-intl"
            ])
          ];
        };

        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          document-font-name = "IBM Plex Sans 10";
          font-name = "IBM Plex Sans 10";
          gtk-theme = "adw-gtk3-dark";
          icon-theme = "Tela-dark";
          monospace-font-name = "Google Sans Code 11";
        };

        "org/gnome/desktop/peripherals/mouse" = {
          accel-profile = "flat";
          speed = 1.0;
        };

        "org/gnome/nautilus/list-view" = {
          default-column-order = [
            "name"
            "size"
            "type"
            "owner"
            "group"
            "permissions"
            "date_modified"
            "date_accessed"
            "date_created"
            "recency"
            "detailed_type"
          ];
          default-visible-columns = [
            "name"
            "size"
            "type"
            "date_modified"
          ];
          default-zoom-level = "medium";
        };

        "org/gnome/nautilus/preferences" = {
          default-folder-viewer = "list-view";
          search-filter-time-type = "last_modified";
        };

        "org/gnome/shell/extensions/clipboard-indicator" = {
          history-size = 100;
          move-item-first = true;
        };

        "org/gnome/settings-daemon/plugins/color" = {
          night-light-enabled = true;
          night-light-schedule-automatic = false;
          night-light-schedule-from = 18.0;
          night-light-schedule-to = 6.0;
          night-light-temperature = lib.gvariant.mkUint32 4700;
        };

        "org/gnome/desktop/peripherals/keyboard" = {
          delay = lib.gvariant.mkUint32 300;
          repeat-interval = lib.gvariant.mkUint32 20;
        };

        "org/gnome/shell/extensions/dash-to-panel" = {
          panel-positions = ''{"0":"BOTTOM"}'';
          panel-sizes = ''{"0":48}'';
          panel-element-positions = builtins.toJSON {
            "0" = [
              {
                element = "showAppsButton";
                visible = true;
                position = "stackedTL";
              }
              {
                element = "activitiesButton";
                visible = false;
                position = "stackedTL";
              }
              {
                element = "leftBox";
                visible = true;
                position = "stackedTL";
              }
              {
                element = "taskbar";
                visible = true;
                position = "centerMonitor";
              }
              {
                element = "centerBox";
                visible = true;
                position = "stackedBR";
              }
              {
                element = "rightBox";
                visible = true;
                position = "stackedBR";
              }
              {
                element = "dateMenu";
                visible = true;
                position = "stackedBR";
              }
              {
                element = "systemMenu";
                visible = true;
                position = "stackedBR";
              }
              {
                element = "desktopButton";
                visible = true;
                position = "stackedBR";
              }
            ];
          };
        };
      };

      gtk = {
        enable = true;
        colorScheme = "dark";
        gtk4.theme = config.gtk.theme;

        cursorTheme = {
          inherit (config.home.pointerCursor) package name size;
        };

        font = {
          name = "IBM Plex Sans";
          size = 10;
        };

        iconTheme = {
          name = "Tela-dark";
          package = pkgs.tela-icon-theme;
        };

        theme = {
          name = "adw-gtk3-dark";
          package = pkgs.adw-gtk3;
        };
      };

      # Home Manager owns GTK appearance files previously generated by KDE.
      gtk.gtk2.force = true;
      xdg.configFile = {
        "gtk-3.0/settings.ini".force = true;
        "gtk-4.0/settings.ini".force = true;
        "gtk-4.0/gtk.css".force = true;
      };

      home.persistence."/persist".directories = [
        ".config/dconf"
        ".local/share/keyrings"
      ];
    };
}
