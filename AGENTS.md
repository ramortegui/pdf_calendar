# Working on PdfCalendar

PdfCalendar is a Phoenix 1.7 app that turns a month and year into a downloadable
PDF. Run commands from the repository root. Ecto validates the form in memory.
No database setup or migrations are required.

## Follow a calendar request

1. `lib/pdf_calendar_web/router.ex` routes `GET /` to
   `PdfCalendarWeb.PageController.index/2`. The form lives in
   `lib/pdf_calendar_web/templates/page/index.html.eex`. `PageView` supplies the
   dropdown options and UTC defaults. The year list spans ten years on
   either side of the current year.
2. `POST /` calls `download/2` in `lib/pdf_calendar_web/controllers/page_controller.ex`.
   It passes the submitted date to `PdfCalendar.Pcal.changeset/2` in
   `lib/pdf_calendar/pcal.ex`. Both fields are required integers. Valid months
   are 1–12 and valid years are 1–2999. Invalid input redisplays the form with errors.
3. For a valid date, `PdfCalendar.Pcal.generate_pdf!/1` runs `pcal` and
   Ghostscript's `ps2pdf`. It removes the temporary PostScript file and
   returns the PDF bytes. The controller sends them as `<month>_<year>.pdf`.

## Set up and run

Use the Elixir, Erlang/OTP and Node.js versions in `.tool-versions`.
Both GitHub Actions workflows read this file. With asdf and the corresponding
plugins, run `asdf install`. Check `elixir --version` and `node --version`
if setup fails.

Install `pcal` and Ghostscript on the host that runs Phoenix. Linux development
also uses `inotify-tools` for live reload. On Debian or Ubuntu, run
`sudo apt-get install pcal ghostscript inotify-tools`. Check the executables
with `command -v pcal && command -v ps2pdf && command -v gs`.

On a fresh Mix installation, run `mix local.hex` and `mix local.rebar` once.
Fetch Mix dependencies first. The formatter imports Phoenix, and
`assets/package.json` resolves `phoenix` and `phoenix_html` from `../deps/`.

```sh
mix deps.get --check-locked
npm ci --prefix assets
mix phx.server
```

Open <http://localhost:4000>. Phoenix starts the webpack watcher in development.
Edit frontend sources in `assets/`. Keep generated files in `priv/static/`,
`_build/`, `deps/`, `cover/` and `node_modules/` out of commits.

## Verify changes

Run the relevant ExUnit test file for a focused check.

```sh
# Month and year validation
mix test test/pdf_calendar/pcal_test.exs
# Form, invalid submissions and a real PDF download
mix test test/pdf_calendar_web/controllers/page_controller_test.exs
```

For a manual check, submit the form for March of the current year.
Check that `3_<year>.pdf` opens and shows the selected month and year.

Run the CI checks before opening a PR. Use `mix test` for a quick run
or `mix test --cover` to enforce the 80% project threshold and generate
HTML reports in `cover/`.

```sh
mix format --check-formatted
mix credo --strict
mix security
mix test --cover
npm ci --prefix tools/lint --ignore-scripts
npm run lint --prefix tools/lint
npm run deploy --prefix assets
```

See [security checks](docs/security.md) for the Sobelow policy and
[frontend lint](tools/lint/README.md) for the Biome configuration.
