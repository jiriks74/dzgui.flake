{
  description = "A flake providing `dzgui` - a better way of launching DayZ on Linux.";

  inputs.nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    formatter.${system} = pkgs.alejandra;

    packages.${system} = rec {
      dzgui = pkgs.callPackage ./package.nix {};
      default = dzgui;
    };

    apps.${system} = rec {
      dzgui = {
        type = "app";
        program = "${self.packages.${system}.dzgui}/bin/dzgui";
      };
      default = dzgui;
    };

    devShells.${system}.default = pkgs.mkShell {
      inputsFrom = [self.packages.${system}.dzgui];
      packages = [
        pkgs.alejandra
        pkgs.python313
      ];
    };
  };
}
