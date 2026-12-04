{
  _config,
  pkgs,
  ...
}: let
  javaPackages = with pkgs; [
    jdt-language-server
    spring-boot-cli
    maven
    jdk
  ];

  # Only what `./mvnw spotless:apply` needs; the wrapper downloads Maven itself.
  javaFormatPackages = with pkgs; [
    jdk21
  ];

  nodePackages = with pkgs; [
    nodejs
    bun
    oxfmt
    oxlint
    pnpm
    typescript-language-server
    svelte-language-server
    # tailwindcss-language-server
    # yaml-language-server
    prettierd
  ];

  pythonPackages = with pkgs; [
    uv
    python3
    ruff
    ty
  ];

  goPackages = with pkgs; [
    go
    gopls
    gotools # goimports, stringer, etc.
    gofumpt
    gcc # C compiler for cgo (Laravel Go's `go run`)
    # air
    # templ
  ];

  gleamPackages = with pkgs; [
    beam28Packages.erlang
    gleam
    rebar3
  ];

  crystalPackages = with pkgs; [
    crystal_1_14
  ];

  OCamlPackages = with pkgs; [
    ocaml
    opam
    dune_3
    ocamlPackages.ocaml-lsp
    ocamlformat_0_26_2
  ];

  rustPackages = with pkgs; [
    rustup
  ];

  nixPackages = with pkgs; [
    nil # nix lsp
    alejandra # nix formatter
  ];

  cppPackages = with pkgs; [
    clang
    gcc
    clang-tools
    gdb
  ];

  phpPackages = [
    (pkgs.callPackage ../pkgs/laravel-cli.nix {})
  ];

  luaPackages = with pkgs; [
    stylua
    lua-language-server
  ];
in {
  home.packages =
    goPackages
    # ++ javaPackages
    ++ javaFormatPackages
    ++ nodePackages
    ++ pythonPackages
    # ++ gleamPackages
    ++ rustPackages
    # ++ crystalPackages
    ++ nixPackages
    ++ luaPackages
    ++ phpPackages
    # ++ cppPackages
    # ++ OCamlPackages
    ;
}
