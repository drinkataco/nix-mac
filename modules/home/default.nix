{
  features,
  lib,
  pkgs,
  ...
}:
let
  activationReadlink = pkgs.runCommand "activation-readlink" { } ''
    mkdir -p "$out/bin"
    ln -s ${pkgs.coreutils}/libexec/gnubin/readlink "$out/bin/readlink"
  '';
in
{
  imports = [
    ./direnv.nix
    ./dotfiles.nix
    ./gpg.nix
    ./herdr.nix
    ./krew.nix
    ./media-keys.nix
    ./node.nix
    ./ssh.nix
    ./syncthing.nix
    ./tmux.nix
    ./uv.nix
    ./claude-plugins.nix
  ]
  ++ lib.optionals features.gamesDir [
    ./games.nix
  ];

  home.stateVersion = "25.05";
  # Home Manager master trails nixpkgs-unstable's release number between branch cuts.
  home.enableNixpkgsReleaseCheck = false;

  programs.home-manager.enable = true;
  home.extraActivationPath = [ activationReadlink ];
}
