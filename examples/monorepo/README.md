# monorepo example

Multi-package workspace. Lane whitelist uses workspace-prefixed lanes (`packages/web/*`, `packages/api/*`, `packages/shared`) so each plan declares which package it owns.

Land-check runs the workspace test suite via `pnpm -r test`.
