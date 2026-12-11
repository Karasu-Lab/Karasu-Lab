{
  description = "Karasu Lab web monorepo development environment";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          githubPackagesToken = pkgs.writeShellScript "github-packages-token" ''
            exec ${pkgs.gh}/bin/gh auth token
          '';
          npmrcAuthFile = pkgs.writeText "npmrc-auth" ''
            //npm.pkg.github.com/:tokenHelper=${githubPackagesToken}
          '';
          dockerConfig = pkgs.writeTextDir "config.json" ''
            {
              "cliPluginsExtraDirs": [
                "${pkgs.docker-compose}/libexec/docker/cli-plugins",
                "${pkgs.docker-buildx}/libexec/docker/cli-plugins"
              ]
            }
          '';
          devPortOverride = pkgs.writeText "dev-port-override.cjs" ''
            const path = require('node:path');
            const ports = {
              'auth.karasu256.com': '3000',
              'sso.karasu256.com': '3001',
              'accounts.karasu256.com': '3002',
            };
            let name;
            try {
              name = require(path.join(process.cwd(), 'package.json')).name;
            } catch {}
            const port = ports[name];
            if (port) {
              const argv = process.argv;
              for (let i = 0; i < argv.length; i++) {
                if (argv[i] === '--port' || argv[i] === '-p') argv[i + 1] = port;
                else if (argv[i].startsWith('--port=')) argv[i] = '--port=' + port;
              }
            }
          '';
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nodejs_24
              node-gyp
              pnpm
              python3
              git
              gh
              docker
              docker-compose
              docker-buildx
              cacert
            ];
            shellHook = ''
              export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/docker.sock"
              export DOCKER_CONFIG="$PWD/.direnv/docker"
              mkdir -p "$DOCKER_CONFIG"
              cp -f --no-preserve=mode ${dockerConfig}/config.json "$DOCKER_CONFIG/config.json"
              export PATH="$PATH:/run/wrappers/bin"
            '';
            env = {
              COMPOSE_PROGRESS = "quiet";
              COMPOSE_BAKE = "false";
              SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
              NODE_OPTIONS ="--require ${devPortOverride}";
              npm_config_manage_package_manager_versions = "false";
              PNPM_CONFIG_NPMRC_AUTH_FILE = "${npmrcAuthFile}";
            };
          };
        }
      );
    };
}
