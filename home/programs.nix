{ pkgs, ... }:
let
  fhsZulu8 = pkgs.buildFHSEnv {
    name = "zulu8-env";
    targetPkgs = pkgs: [ pkgs.zulu8 ];
  };
  cursor = pkgs.stdenv.mkDerivation rec {
    pname = "cursor";
    version = "0.45.7"; # example version

    src = pkgs.fetchurl {
      url = "https://downloads.cursor.com/production/b753cece5c67c47cb5637199a5a5de2b7100c18f/linux/x64/Cursor-1.6.35-x86_64.AppImage";
      sha256 = "sha256-62u8snx9nbJtsg7uROZNVzo3macrkTghTCep943e8+I=";
    };

    nativeBuildInputs = [ pkgs.appimage-run ];

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      mkdir -p $out/bin
      cp $src $out/cursor.AppImage
      chmod +x $out/cursor.AppImage

      # launcher wrapper
      cat > $out/bin/cursor <<EOF
      #!${pkgs.bash}/bin/bash
      exec ${pkgs.appimage-run}/bin/appimage-run $out/cursor.AppImage "\$@"
      EOF
      chmod +x $out/bin/cursor

      # desktop entry
      mkdir -p $out/share/applications
      cat > $out/share/applications/cursor.desktop <<EOF
      [Desktop Entry]
      Name=Cursor
      Comment=AI-powered code editor
      Exec=$out/bin/cursor %U
      Terminal=false
      Type=Application
      Icon=cursor
      Categories=Development;IDE;
      EOF
    '';

    meta = with pkgs.lib; {
      description = "Cursor Code editor packaged via AppImage";
      homepage = "https://cursor.sh/";
      license = licenses.unfree; # adjust if needed
      platforms = [ "x86_64-linux" ];
      mainProgram = "cursor";
    };
  };
  cursor-agent = pkgs.stdenv.mkDerivation {
    pname = "cursor-agent";
    version = "2025.09.18-7ae6800";

    src = pkgs.fetchurl {
      url = "https://downloads.cursor.com/lab/2025.09.18-7ae6800/linux/x64/agent-cli-package.tar.gz";
      sha256 = "sha256-t+p5+vfLdwww6CBo2FbH/4u19TG7mxU5Ob2+lcceek0=";
    };

    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [
      pkgs.stdenv.cc.cc.lib
      pkgs.glibc
    ];

    installPhase = ''
      runHook preInstall
      mkdir -p $out/bin
      cp -r * $out/
      ln -s $out/cursor-agent $out/bin/cursor-agent
      runHook postInstall
    '';
  };
in
{
  home.packages = with pkgs; [
    # applications
    celluloid
    libreoffice
    vesktop # discord replacement that doesn't suck on linux
    imv
    cursor
    cursor-agent

    # misc (temp)
    wget
    gh
    postgresql_16
    nodejs

    # volume, brightness, and player controls
    pamixer
    playerctl
    brightnessctl

    # fonts
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    nerd-fonts.dejavu-sans-mono
    dejavu_fonts

    zulu
    fhsZulu8

    lutris

    vscode

    jq
    networkmanager
    bluez-experimental
    playerctl

    (rust-bin.nightly.latest.default.override {
      extensions = [ "rust-src" "rustfmt" "clippy" "rust-docs" ];
      targets = [ "x86_64-unknown-linux-gnu" "wasm32-unknown-unknown" ];
    })
  ];
}
