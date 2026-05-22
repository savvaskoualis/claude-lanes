# dotnet-modular-monolith example

A modular .NET monolith (multiple modules under `src/Modules/<Module>/`). Lane whitelist uses `backend/*` so each backend module can have its own plan in flight without crossing module boundaries.

Land-check runs the .NET test suite.
