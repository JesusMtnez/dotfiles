{ pkgs, lib, ... }:
{
  nixpkgs = {
    config.allowUnfree = true;
  };

  catppuccin = {
    autoEnable = true;
    enable = true;
    flavor = "frappe";
  };

  fonts.fontconfig.enable = true;

  programs = {
    autofirma.enable = true;
    autofirma.firefoxIntegration.profiles.default.enable = true;
    home-manager.enable = true;
    gpg.enable = true;
    java.enable = true;
    ssh = {
      enable = true;
      enableDefaultConfig = false;
    };
  };

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  services.syncthing = {
    enable = true;
    tray = {
      enable = true;
      package = pkgs.syncthingtray;
    };
  };

  systemd.user.services.syncthingtray.Service.ExecStart =
    lib.mkForce "${pkgs.bash}/bin/bash -c '${pkgs.coreutils}/bin/sleep 5; ${pkgs.syncthingtray-minimal}/bin/syncthingtray --wait'";

  services.flatpak = {
    uninstallUnmanaged = false;
    update.onActivation = true;
    update.auto.enable = true;
    update.auto.onCalendar = "daily";
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
      {
        name = "artcraft-oci";
        location = "https://getartcraft.com/artcraft-oci.flatpakrepo";
      }
    ];
    packages = [
      {
        origin = "artcraft-oci";
        appId = "ai.storyteller.gridcraft";
      }
      {
        origin = "artcraft-oci";
        appId = "ai.storyteller.wordcraft";
      }
      {
        origin = "artcraft-oci";
        appId = "ai.storyteller.pdfcraft";
      }
    ];
    overrides.settings = {
      "ai.storyteller.gridcraft".Context.sockets = [ "!fallback-x11" ];
      "ai.storyteller.wordcraft".Context.sockets = [ "!fallback-x11" ];
      "ai.storyteller.pdfcraft".Context.sockets = [ "!fallback-x11" ];
    };
  };

  home.stateVersion = "26.11";
}
