_: {
  programs.zellij.enable = true;

  home.file.".config/zellij/config.kdl".source = ./zellij.kdl;

  home.file.".config/zellij/layouts/default.kdl".source = ./zellij-layout.kdl;
}
