{
  description = "Pacific Blog — elm-pages v3 dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            bun
            nodejs_22
            just
            nodePackages.markdownlint-cli2
            nixpkgs-fmt
          ];

          shellHook = ''
            echo ""
            echo "Pacific Blog dev shell"
            echo "─────────────────────────────────"
            echo "  bun              $(bun --version)"
            echo "  node             $(node --version)"
            echo "  just             $(just --version)"
            echo "  markdownlint-cli2  $(markdownlint-cli2 --version 2>/dev/null || echo 'installed')"
            echo "  nixpkgs-fmt      installed"
            echo ""

            if [ -f package.json ]; then
              bun install --frozen-lockfile 2>/dev/null || bun install
            fi
          '';
        };
      });
}
