# 01 - Getting Started

## Prerequisites

| Tool | Version | Install |
|---|---|---|
| Flutter SDK | 3.50.4 (`.fvmrc`) | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Dart SDK | 3.14.4 | Included with Flutter |
| Melos | 6.3.3 | Activated by `make setup` |
| Xcode | 16+ | App Store (macOS, for iOS builds) |
| Android Studio | Latest | [developer.android.com](https://developer.android.com/studio) |

## First-Time Setup

### 1. Clone the Repository

```bash
git clone https://github.com/danielrgb23/quiz_technical_app.git
cd quiz_technical_app/app
```

### 2. Run Setup

```bash
make setup
```

This single command will:
1. Install Melos globally
2. Resolve all workspace dependencies (`flutter pub get`)
3. Create a placeholder `firebase_options.dart` if the real one is missing
4. Run `build_runner` in all packages, dependencies first (generates Freezed models, injectable DI, auto_route, JSON serialization)
5. Generate localization files (`flutter gen-l10n`)

### 3. Run the App

```bash
# Terminal
make run-quiz-dev
```

The **dev** flavor uses fake data sources, so no backend API is needed.

## Project Overview

```
app/
├── quiz_app/               # The app: entry points, DI, routes
├── packages/
│   ├── core/               # Foundation (all packages depend on this)
│   ├── design_system/      # UI components
│   ├── shared/             # Cross-cutting concerns
│   ├── modules/            # Business logic (no UI)
│   └── features/           # UI + presentation
├── scripts/                # Automation scripts
├── Makefile                # Developer commands
└── melos.yaml              # Workspace configuration
```

## Day-to-Day Workflow

### After Pulling Changes

```bash
make bootstrap   # Resolve dependencies
make gen         # Regenerate code
make l10n        # Regenerate localizations
```

### After Modifying a Freezed Model or DTO

```bash
make gen
```

### After Modifying an ARB Translation File

```bash
make l10n
```

### Before Pushing

```bash
make ci          # Runs analyze + format check + test
```

## Troubleshooting

### "Could not resolve..." dependency errors

```bash
make bootstrap
```

### Generated files are out of date or corrupted

```bash
make gen-clean   # Cleans caches and regenerates everything
```

### Everything is broken

```bash
make clean-all   # Nuclear option: removes ALL generated files
make setup       # Rebuild from scratch
```

## Next Steps

- [02 - Architecture](02-architecture.md) — Understand the project structure
- [06 - Dependency Injection](06-dependency-injection.md) — How DI and environments work
- [07 - Routing](07-routing.md) — How navigation works across features
