{ pkgs, unstable, own, ... }:

{
  # cargo and steel plugin builds from base need a c toolchain
  imports = [ ./dev-toolchain.nix ];

  environment.systemPackages = import ../../../packages/base.nix { inherit pkgs unstable own; } ++ [
    # ssh sessions from ghostty arrive with TERM=xterm-ghostty
    pkgs.ghostty.terminfo

    # network debugging
    pkgs.conntrack-tools
    pkgs.tcpdump
  ];
}
