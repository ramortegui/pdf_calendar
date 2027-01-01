# PdfCalendar [![Elixir CI](https://github.com/ramortegui/pdf_calendar/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/ramortegui/pdf_calendar/actions/workflows/ci.yml)

![pdf_calendar](https://github.com/ramortegui/pdf_calendar/blob/master/assets/static/images/pdfcalendar.png)

PdfCalendar generates a downloadable PDF calendar for a selected month and year.

## Development

Use the [development guide](AGENTS.md) to [start Phoenix](AGENTS.md#set-up-and-run),
trace PDF generation, and [run the tests](AGENTS.md#verify-changes).
Codex and Claude Code share this guide.

## Build a release

The application uses native Mix releases. Install the [development prerequisites](AGENTS.md#set-up-and-run)
and run these commands from the project root.

```sh
MIX_ENV=prod mix deps.get --only prod --check-locked
npm ci --prefix assets
npm run deploy --prefix assets
MIX_ENV=prod mix phx.digest
MIX_ENV=prod mix release
```

The release host needs `pcal` and Ghostscript on `PATH`. Configure `PHX_HOST`
and `SECRET_KEY_BASE` in the deployment environment. Generate the secret once
with `mix phx.gen.secret`. The release binds to `127.0.0.1` on `PORT` (default
4001) and expects a [local HTTPS reverse proxy](docs/security.md#deployment).
Start it with `_build/prod/rel/pdf_calendar/bin/pdf_calendar start`.
