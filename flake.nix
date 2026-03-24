{
  description = "Nix package for ZubeidHendricks/youtube-mcp-server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        packages = rec {
          youtube-mcp-server = pkgs.buildNpmPackage.override { nodejs = pkgs.nodejs_22; } rec {
            pname = "youtube-mcp-server";
            version = "1.0.0";

            src = pkgs.fetchFromGitHub {
              owner = "ZubeidHendricks";
              repo = "youtube-mcp-server";
              rev = "4152fb93fc4da723e3c6092e6c63497fc571e5a2";
              hash = "sha256-ApWkf7Q3MMjd16MnU4QOYNUQBBCHz7kkaEsR+sdFvRI=";
            };

            postPatch = ''
              cp ${./package-lock.json} package-lock.json
            '';

            npmDepsHash = "sha256-L73Rs4PYE5hs6UERKe0zdf3GiMk7/hg+yeUQD5JI/TY=";

            buildPhase = ''
              runHook preBuild
              npx tsc
              runHook postBuild
            '';

            # Fix youtube-transcript: its package.json has "type":"module" but "main"
            # points to a CJS bundle, so Node resolves it as ESM with no named exports.
            # Patch "main" to point to the real ESM bundle.
            postInstall = ''
              sed -i 's|"main": "dist/youtube-transcript.common.js"|"main": "dist/youtube-transcript.esm.js"|' \
                $out/lib/node_modules/zubeid-youtube-mcp-server/node_modules/youtube-transcript/package.json
            '';

            dontNpmBuild = true;
          };

          default = youtube-mcp-server;
        };
      }
    ) // {
      overlays.default = final: prev: {
        youtube-mcp-server = self.packages.${final.stdenv.hostPlatform.system}.youtube-mcp-server;
      };
    };
}
