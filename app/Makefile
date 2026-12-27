.PHONY: setup firebase-stub bootstrap gen l10n analyze test format clean all run-quiz-dev run-quiz-stg ci help

MAKE := make

# Run melos through Flutter's bundled Dart SDK: a standalone dart SDK in PATH
# can't resolve Flutter packages. It has to be the globally activated melos
# (`make setup` does it): started from the workspace's own dependency it aborts
# with "Could not find global installation of melos".
# --no-select skips the interactive package selection prompt.
MELOS_VERSION := 6.3.3
MELOS := flutter pub global run melos

# ============================================================================
# MonoApp - Developer Makefile
# ============================================================================

## Setup & Bootstrap --------------------------------------------------------

setup: ## First-time setup: bootstrap workspace dependencies
	@echo "=> Bootstrapping workspace..."
	flutter pub global activate melos $(MELOS_VERSION)
	flutter pub get
	@$(MAKE) firebase-stub
	@$(MAKE) gen
	@$(MAKE) l10n
	@echo "=> Done! Run 'make run-quiz-dev' to start the app."

firebase-stub: ## Create a placeholder firebase_options.dart if the real one is missing
	@test -f quiz_app/lib/firebase_options.dart || cp quiz_app/lib/firebase_options.example.dart quiz_app/lib/firebase_options.dart

bootstrap: ## Resolve all workspace dependencies
	flutter pub get

## Code Generation ----------------------------------------------------------

gen: ## Run build_runner in all packages (sequential, topological order via melos)
	$(MELOS) run gen --no-select

gen-clean: ## Clean build_runner cache and regenerate everything
	$(MELOS) run gen:clean --no-select
	@$(MAKE) gen

l10n: ## Generate localization files for all packages
	$(MELOS) run l10n --no-select

## Quality ------------------------------------------------------------------

analyze: ## Run dart analyze across the workspace
	dart analyze
	@echo "=> Checking for hardcoded UI strings..."
	@./scripts/check_hardcoded_strings.sh

test: ## Run tests in all packages
	$(MELOS) run test --no-select

format: ## Format all Dart files
	dart format .

format-check: ## Check formatting of versioned files (generated code is ignored)
	dart format --output=none --set-exit-if-changed $$(git ls-files '*.dart')

ci: analyze format-check test ## Run full CI pipeline (analyze + format check + test)

## Run Apps -----------------------------------------------------------------

run-quiz-dev: ## Run quiz_app with dev flavor (Android)
	@cd quiz_app && flutter run --flavor dev --dart-define-from-file=env/dev.json

run-quiz-stg: ## Run quiz_app with stg flavor (Android)
	@cd quiz_app && flutter run --flavor stg -t lib/main_stg.dart --dart-define-from-file=env/stg.json

run-quiz-prod: ## Run quiz_app with prod flavor (Android)
	@cd quiz_app && flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json

# iOS ainda não tem schemes por flavor (bundle id único com.quizmobile.app).
run-quiz-dev-ios: ## Run quiz_app dev on iOS (sem flavor scheme)
	@cd quiz_app && flutter run --dart-define-from-file=env/dev.json

## Build Apps ---------------------------------------------------------------

build-quiz-apk-debug: ## Build debug APK for quiz_app (dev) - no secrets needed, used by CI
	@cd quiz_app && flutter build apk --debug --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json

build-quiz-apk-dev: ## Build APK for quiz_app (dev)
	@cd quiz_app && flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json

build-quiz-apk-prod: ## Build signed, obfuscated release APK for quiz_app (prod)
	@cd quiz_app && mkdir -p build/symbols && flutter build apk --release --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols

build-quiz-ios-dev: ## Build iOS for quiz_app (dev)
	@cd quiz_app && flutter build ios -t lib/main_dev.dart --dart-define-from-file=env/dev.json --no-codesign

build-quiz-ios-prod: ## Build iOS for quiz_app (prod)
	@cd quiz_app && flutter build ios -t lib/main_prod.dart --dart-define-from-file=env/prod.json --no-codesign

## Client App Generation ----------------------------------------------------

create-app: ## Create a new client app (usage: make create-app NAME=client_acme DISPLAY="Acme Corp" BUNDLE=com.acme.app)
	@if [ -z "$(NAME)" ] || [ -z "$(DISPLAY)" ] || [ -z "$(BUNDLE)" ]; then \
		echo "Usage: make create-app NAME=client_acme DISPLAY=\"Acme Corp\" BUNDLE=com.acme.app"; \
		exit 1; \
	fi
	./scripts/create_app.sh --name "$(NAME)" --display-name "$(DISPLAY)" --bundle-id "$(BUNDLE)"

## Cleanup ------------------------------------------------------------------

clean: ## Clean all packages (flutter clean + remove generated files)
	$(MELOS) run clean --no-select
	@echo "=> Cleaned."

clean-all: clean ## Deep clean: remove all generated code, caches, and pods
	@echo "=> Removing generated files..."
	@find . -name "*.g.dart" -delete 2>/dev/null || true
	@find . -name "*.freezed.dart" -delete 2>/dev/null || true
	@find . -name "*.gr.dart" -delete 2>/dev/null || true
	@find . -name "*.module.dart" -delete 2>/dev/null || true
	@find . -name "*.config.dart" -delete 2>/dev/null || true
	@find . -type d -name ".dart_tool" -exec rm -rf {} + 2>/dev/null || true
	@find . -type d -name "build" -exec rm -rf {} + 2>/dev/null || true
	@echo "=> Deep clean complete. Run 'make setup' to rebuild."

## Help ---------------------------------------------------------------------

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-24s\033[0m %s\n", $$1, $$2}'

.DEFAULT_GOAL := help
