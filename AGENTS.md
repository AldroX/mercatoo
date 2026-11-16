# AGENTS.md — mercatto (Flutter)

## What exists

- Minimal Flutter scaffold. Only `lib/main.dart` exists (Hello World `MaterialApp`). Entrypoint: `lib/main.dart`.
- `pubspec.yaml`: Flutter SDK only; dev deps `flutter_test` and `flutter_lints ^6.0.0`. SDK constraint `^3.12.2`.
- `analysis_options.yaml` extends `package:flutter_lints/flutter.yaml`.
- Nothing else is implemented: no `test/` folder, no Riverpod, GoRouter, Drift, Decimal, Freezed, or feature modules.
- `PROMPT_MAESTRO.MD` describes the target product (offline-first commercial app, Clean Architecture, feature-first, SQLite/Drift, Decimal money). It is a requirements/spec document in Spanish, NOT implemented code — do not assume its stack or modules exist. None of Riverpod, Drift, Decimal, etc. are in `pubspec.yaml` yet.
- Not a git repository yet (no `.git`). No CI workflows or pre-commit config exist.

## Commands (verified in this environment)

- `flutter pub get` — install dependencies. Already done; `.dart_tool/` exists.
- `flutter analyze` — static analysis with flutter_lints. Clean on current code; run before considering a change done.
- `flutter test` — errors with `Test directory "test" not found` until a `test/` folder exists.
- Android builds: `android/` has the Gradle wrapper (`gradlew.bat` / `gradlew`).
- Flutter SDK 3.44.8 / Dart 3.12.2 is installed — no install step needed.

## Repo conventions

- Commit `pubspec.lock` together with `pubspec.yaml` changes.
- Never commit `.dart_tool/`, `.idea/`, `*.iml`, `/build/`, `/coverage/` (gitignored).

## When adding dependencies

- The target stack (Riverpod, Drift, Decimal, Freezed, GoRouter, ...) is planned in `PROMPT_MAESTRO.MD` but NOT installed. Add packages to `pubspec.yaml`, run `flutter pub get`, then commit `pubspec.yaml` + `pubspec.lock` together.

## Instruction sources that matter

- `PROMPT_MAESTRO.MD` — product spec/vision in Spanish (target architecture: Clean Architecture, feature-first, offline-first, local SQLite/Drift, Decimal money). Read it before implementing features.
- Project-control MCP — source of truth for implementation progress. Project: **"Aplicación de gestión comercial Flutter"** — 10 phases (P00–P09), all tasks currently pending. Workflow: `project-control_get_project_status` → `project-control_get_task <id>` → `project-control_start_task` → implement → `project-control_complete_task` (evidence: summary + filesChanged + testsExecuted, plus verification). Never keep a separate task list that conflicts with it.
- **P00 (Arquitectura y diseño técnico) gates the functional phases.** `P00-T08` requires the technical design to be documented and approved as the entry condition before starting P01+. Do not begin functional implementation until P00 is done.
- Task order is **not** sequential by ID: e.g. `P01-T01` depends on `P01-T02`. Always follow each task's `dependencies` / `get_next_task`, never assume `-T01` runs before `-T02`.
- Every task declares `requiredChecks` (currently `flutterAnalyze`, `flutterTest`) — satisfy them before completing. Note `flutter test` fails until a `test/` folder exists, so the first test-bearing task must create one.
- The MCP's own check runner spawns `flutter` itself. If it reports `spawn flutter ENOENT` (while `flutter analyze` works in your shell), that is the MCP server's PATH — not a repo failure. Restart the server with Flutter on PATH before trusting a check result.
- Never change task IDs, dependencies, or acceptance criteria from the agent. If a dependency looks wrong, report it to the maintainer instead of editing the plan.
- Task counts and IDs change as work progresses — query the live MCP instead of trusting any count written in this file.
