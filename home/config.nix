{ config
, options
, pkgs
, inputs
, ...
}:
let
  inherit (pkgs) lib;
in
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home = {
    username = lib.mkDefault "david";
    homeDirectory = lib.mkDefault "/home/david";

    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you do
    # want to update the value, then make sure to first check the Home Manager
    # release notes.
    stateVersion = "23.11"; # Please read the comment before changing.
  };

  imports = [
    ./programs.nix
    ./stylix
  ];

  home.sessionVariables = {
    EDITOR = "code";
    BROWSER = "chromium";
    TERMINAL = config.home.terminal;
  };

  # add imv desktop file
  xdg.desktopEntries = {
    imv = {
      name = "imv";
      genericName = "Image viewer";
      exec = "imv %F";
      terminal = false;
      categories = [ "Graphics" "2DGraphics" "Viewer" ];
      mimeType = [
        "image/bmp"
        "image/gif"
        "image/jpeg"
        "image/jpg"
        "image/pjpeg"
        "image/png"
        "image/tiff"
        "image/x-bmp"
        "image/x-pcx"
        "image/x-png"
        "image/x-portable-anymap"
        "image/x-portable-bitmap"
        "image/x-portable-graymap"
        "image/x-portable-pixmap"
        "image/x-tga"
        "image/x-xbitmap"
        "image/heif"
        "image/avif"
      ];
    };
  };

  programs.home-manager.enable = true;
}
