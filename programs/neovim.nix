{pkgs, ...}: {
  home.packages = [ pkgs.tree-sitter ];

  xdg.configFile."nvim/init.lua".source = ./neovim.lua;
}
