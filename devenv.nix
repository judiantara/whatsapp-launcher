{ pkgs, ... }:

let
  workdir = "${toString ./.}";
in
{
  env = {
    WORKDIR = "${workdir}";
  };

  enterShell = ''
  '';

  packages = with pkgs; [
    curl
    coreutils
    gnugrep
    gnumake
  ];

  languages.rust = {
    enable = true;
    channel = "stable";
    components = [
      "rustc"
      "cargo"
      "clippy"
      "rustfmt"
      "rust-analyzer"
      "rust-src"
    ];
  };
}
