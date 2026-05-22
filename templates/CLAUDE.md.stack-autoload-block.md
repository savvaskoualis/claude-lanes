<!-- claude-lanes:stack-autoload:start -->
## Stack-aware skill auto-load

Load these skills *eagerly* whenever the listed file globs are in scope. "In scope" = part of the diff, part of the file being read, or named in the task.

This section is a **template** — edit the rows for your actual stack. Delete rows that don't apply; add rows for your stack's idioms.

### Example: C# backend (`*.cs`, `*.csproj`)

Always-on:
- `dotnet-skills:csharp-coding-standards`
- `dotnet-skills:csharp-type-design-performance`

When the change touches:
- HTTP / minimal-API → `dotnet-skills:csharp-api-design`
- EF Core → `dotnet-skills:efcore-patterns` + `dotnet-skills:database-performance`
- async / threading → `dotnet-skills:csharp-concurrency-patterns`

### Example: TS/React frontend (`*.ts`, `*.tsx`)

Always-on: (declare your stack's lib choices in a memory anchor — Tailwind v4 / Radix / CVA / etc.)

When the change touches:
- Tailwind config → `tailwindcss-plugins`
- New form → `react-hook-form` + Zod

### Load discipline

- Don't load eagerly out of scope.
- Don't reload a skill already loaded in this session.
- When in doubt about applicability, invoke it — wasted Skill call ≪ shipping non-idiomatic code.
<!-- claude-lanes:stack-autoload:end -->
