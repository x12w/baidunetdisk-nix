{
  description = "Baidu Netdisk (百度网盘) — Nix flake for version 8.7.0";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      pkgsFor = system: import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = pkgsFor system;
          callPackage = pkgs.lib.callPackageWith (pkgs // pkgs.xorg);
        in
        {
          default = callPackage ./package.nix { };
        }
      );

      # For convenience: nix run github:you/baidunetdisk-nix
      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/baidunetdisk";
        };
      });
    };
}
