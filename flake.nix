{
  description = "A Nix-flake-based development environment";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs =
    inputs:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system: f { pkgs = import inputs.nixpkgs { inherit system; }; }
        );
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs }:
        {
          default = pkgs.mkShellNoCC {
            # The Nix packages installed in the dev environment.
            packages = with pkgs; [
              # --- general purpose --- #
              cocogitto # conventional commit toolkit
              git-cliff # generate changelog
              just # just a command runner
              typos # check misspelling
              zizmor # lint github actions
              prek # better pre-commit
              rumdl # markdown linter
              tombi # toml formatter and linter

              # --- kubernetes ecosystem --- #
              fluxcd # GitOps solution for kubernetes

              # --- dependencies of ./scripts/validate.sh --- #
              kubeconform # kubernetes manifests validator
              kustomize # customization of kubernetes yaml
              yq-go # command-line yaml processor
            ];
            # The shell script executed when the environment is activated.
            shellHook = /* sh */ ''
              # Print the last modified date of "flake.lock".
              git log -1 --format="%cd" --date=format:"%Y-%m-%d" -- flake.lock |
                awk '{printf "\"flake.lock\" last modified on: %s", $1}' &&
                echo " ($((($(date +%s) - $(git log -1 --format="%ct" -- flake.lock)) / 86400)) days ago)"
              # Install git hooks managed by prek.
              prek install --quiet
            '';
          };
        }
      );
    };
}
