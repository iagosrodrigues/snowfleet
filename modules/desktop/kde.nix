{ inputs, ... }:
{
  flake.modules.nixos.kde =
    { pkgs, ... }:
    {
      services = {
        desktopManager.plasma6.enable = true;
        displayManager.plasma-login-manager.enable = true;
        xserver.enable = false;
      };

      # Baloo can start before KWin exports WAYLAND_DISPLAY; its extractor then
      # aborts on every file (Qt finds no display). KWin's wrapper claims its
      # bus name only after updating the activation environment.
      # Raw unit: services.* would also pin a minimal PATH on the daemon.
      systemd.user.units."kde-baloo.service" = {
        overrideStrategy = "asDropin";
        text = ''
          [Unit]
          After=plasma-kwin_wayland.service
        '';
      };

      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        elisa
        khelpcenter
        kmail
        kontact
        konsole
        korganizer
        marble
        oxygen
        print-manager
      ];
    };

  flake.modules.homeManager.kde =
    { pkgs, ... }:
    {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      home = {
        # Cursor (matches programs.plasma.workspace.cursor below). Links the
        # theme into ~/.icons and ~/.local/share/icons: sandboxes that share
        # $HOME but not /etc/profiles (Steam's pressure-vessel runtime, umu)
        # cannot see the profile copy and fall back to another theme.
        # KWin renders the theme's SVGs at any size; X11 clients use its XCursor
        # sizes 24-120 (incl. 30), so keep the size on one of those.
        pointerCursor = {
          enable = true;
          package = pkgs.macos-goldengate-cursor;
          name = "macOS-GoldenGate";
          size = 60;
        };

        sessionVariables = {
          # Wayland compatibility for Electron / Firefox / Qt / GTK apps
          NIXOS_OZONE_WL = "1";
          MOZ_ENABLE_WAYLAND = "1";
          # xcb fallback for apps bundling a Qt without the wayland plugin (DaVinci Resolve)
          # QT_QPA_PLATFORM = "wayland;xcb";
          GDK_BACKEND = "wayland";
        };

        file.".XCompose".text = ''
          include "%L"

          <dead_acute> <c> : "ç" ccedilla
          <dead_acute> <C> : "Ç" Ccedilla
        '';

        # KDE Plasma state that must survive reboots.
        # NOTE: panel layout, taskbar launchers, screen-lock and effects are
        # declared below via plasma-manager, so they are reapplied on every boot
        # and do NOT need persistence. Only list runtime-generated state here.
        persistence."/persist".directories = [
          ".config/kde.org"
          ".config/kdedefaults"
          ".local/share/baloo" # file-search index; rebuilt from scratch on tmpfs otherwise
          ".local/share/kscreen"
          ".local/share/plasma"
          ".local/share/kwalletd"
          # xdg-desktop-portal permission store: remembers "Allow restoring on
          # future sessions" grants (remote desktop, screencast, …).
          ".local/share/flatpak/db"
        ];
        # Global shortcuts, incl. those apps register through the portal
        # (1Password). Symlink, not bind mount: KConfig saves by rename.
        persistence."/persist".files = [
          {
            file = ".config/kglobalshortcutsrc";
            method = "symlink";
          }
        ];
      };

      programs.plasma = {
        enable = true;

        powerdevil = {
          AC = {
            autoSuspend.action = "nothing";
            turnOffDisplay.idleTimeout = "never";
            dimDisplay.enable = false;
          };
          battery = {
            turnOffDisplay.idleTimeout = "never";
            dimDisplay.enable = false;
          };
        };

        # Never lock the screen
        kscreenlocker = {
          autoLock = false;
          lockOnResume = false;
        };

        # Wobbly windows effect
        kwin.effects.wobblyWindows.enable = true;

        workspace = {
          lookAndFeel = "org.kde.breezedark.desktop";
          colorScheme = "BreezeDark";
          widgetStyle = "breeze";
          iconTheme = "breeze-dark";
          cursor = {
            theme = "macOS-GoldenGate";
            size = 60;
          };
        };

        fonts.fixedWidth = {
          family = "Anthrosevka Mono";
          pointSize = 12;
        };

        panels = [
          {
            location = "bottom";
            floating = true;
            widgets = [
              "org.kde.plasma.kickoff"
              {
                iconTasks.launchers = [
                  "applications:com.mitchellh.ghostty.desktop"
                  "applications:dev.zed.Zed.desktop"
                ];
              }
              "org.kde.plasma.marginsseparator"
              "org.kde.plasma.systemtray"
              "org.kde.plasma.digitalclock"
            ];
          }
        ];

        input = {
          keyboard = {
            layouts = [
              {
                layout = "us";
                variant = "intl";
              }
            ];
            repeatDelay = 300;
            repeatRate = 50;
            numlockOnStartup = "on";
          };

          touchpads = [
            {
              enable = true;
              name = "Apple Inc. Magic Trackpad";
              vendorId = "05ac";
              productId = "0265";
              naturalScroll = false;
            }
            {
              enable = true;
              name = "Apple Inc. Magic Trackpad";
              vendorId = "004c";
              productId = "0265";
              naturalScroll = false;
            }
          ];

          mice = [
            {
              enable = true;
              name = "Beken 2.4G Wireless Device";
              vendorId = "1d57";
              productId = "fa60";
              accelerationProfile = "none";
              acceleration = 1.0;
              naturalScroll = false;
            }
            {
              enable = true;
              name = "RDR Crush 80 Mouse";
              vendorId = "320f";
              productId = "5055";
              accelerationProfile = "none";
            }
          ];
        };

        configFile = {
          "kdeglobals"."KDE"."SingleClick".value = false;
          # KWin must launch the input method itself to grant it the Wayland
          # input-method protocol; an XDG-autostarted fcitx5 gets none.
          "kwinrc"."Wayland"."InputMethod".value =
            "/run/current-system/sw/share/applications/org.fcitx.Fcitx5.desktop";
        };
      };
    };
}
