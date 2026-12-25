# Machine to build for. Set HOST in a gitignored .env (e.g. `HOST=macbook`),
# or override per-run with `make build HOST=...`. Falls back to LocalHostName,
# which (unlike ComputerName) macOS doesn't suffix with " (2)" on name clashes.
-include .env
HOST ?= $(shell scutil --get LocalHostName)

# Default target - builds for current machine
build:
	@echo "Building for: $(HOST)"
	nix build .#darwinConfigurations.$(HOST).system \
	   --extra-experimental-features 'nix-command flakes'
	yes | sudo ./result/sw/bin/darwin-rebuild switch --flake .#$(HOST)
	./scripts/brew_no_quarantine.sh

upgrade:
	@echo "Bumping nixpkgs-darwin + home-manager (run 'make build' after to apply)"
	nix flake update nixpkgs-darwin home-manager
