{ pkgs ? import <nixpkgs> {} }:
pkgs.mkShell {
  buildInputs = with pkgs; [
    git
    git-crypt
    neovim
    gcc
    gnumake
    python310
    nodejs
    bash-language-server
    pyright
    clang-tools
    ripgrep
    fd
    cacert
    xclip
  ];
  shellHook = ''
    export WORKSPACE_ROOT="$(pwd -P)/.metadata"
    export LICENSES_DIR="$(pwd -P)/licenses"
    export HOME="$WORKSPACE_ROOT"
    export XDG_CONFIG_HOME="$WORKSPACE_ROOT/.config"
    export XDG_DATA_HOME="$WORKSPACE_ROOT/.local/share"
    export XDG_STATE_HOME="$WORKSPACE_ROOT/.local/state"
    export XDG_CACHE_HOME="$WORKSPACE_ROOT/.cache"
    export GNUPGHOME="$WORKSPACE_ROOT/.gnupg"
    export NVIM_RPLUGIN_MANIFEST="$XDG_DATA_HOME/nvim/rplugin.vim"
    export NIX_SSL_CERT_FILE="${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
    export GIT_CONFIG_NOSYSTEM=1
    export GIT_CONFIG_GLOBAL="$WORKSPACE_ROOT/.gitconfig"
  '';
}
