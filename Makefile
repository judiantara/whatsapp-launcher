MAKEFLAGS += --always-make --no-print-directory --silent

DIR     ?= .
CARGO   ?= cargo
NIX     ?= nix

.DEFAULT_GOAL := help

.ONESHELL: $(MAKECMDGOALS)

help: ## Show this help
	grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'
	echo

build: ## Debug build whatsapp-launcher
	$(CARGO) build

release: clean lint check ## Release build whatsapp-launcher
	$(CARGO) build --release

check: ## Type-check without building
	$(CARGO) check

lint: fmt-check ## Check formatting and run clippy, failing on warnings
	$(CARGO) clippy -- -D warnings

fmt: ## Format the code with rustfmt
	$(CARGO) fmt

fmt-check: ## Fail if code is not rustfmt-formatted
	$(CARGO) fmt --check

clean:
	$(CARGO) clean

install: ## Install whatsapp-launcher into current nix profile
	echo "Installing whatsapp-launcher into your Nix profile..."
	# `.#whatsapp-launcher` (not `.`) so the profile entry is named whatsapp-launcher, not after this directory
	if $(NIX) profile list --json | grep -q '"whatsapp-launcher":'; then \
		$(NIX) profile upgrade whatsapp-launcher; \
	else \
		$(NIX) profile add .#whatsapp-launcher; \
	fi

uninstall: ## Uninstall whatsapp-launcher form current nix profile
	echo "Uninstalling whatsapp-launcher from your Nix profile..."
	$(NIX) profile remove whatsapp-launcher

nix-build: ## Build the flake package (./result/bin/whatsapp-launcher)
	$(NIX) build .#whatsapp-launcher

nix-check: ## Evaluate and check the flake
	$(NIX) flake check

nix-lock: ## Update flake.lock (nixpkgs)
	$(NIX) flake update
