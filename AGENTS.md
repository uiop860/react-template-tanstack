# AGENTS.md

## Product context

This repository is a TanStack Start application for a job application builder.
The product should help a candidate create, tailor, and track applications across resumes, cover letters, and follow-ups.

## Technical direction

- Keep the app in TypeScript with TanStack Start file-based routes.
- Prefer small, composable React components and typed hooks.
- Put reusable UI in `src/components`.
- Put app state hooks in `src/hooks`.
- Put static config, sample data, and pure helpers in `src/lib`.
- Use path aliases via `@/`.
- Use baseui for basic components in `src/components/basic`
