# Working on PdfCalendar

PdfCalendar is a Phoenix 1.4 app that turns a month and year into a downloadable
PDF. Run commands from the repository root. Ecto validates the form in memory.
No database setup or migrations are required.

## Follow a calendar request

1. `lib/pdf_calendar_web/router.ex` routes `GET /` to
   `PdfCalendarWeb.PageController.index/2`. The form lives in
   `lib/pdf_calendar_web/templates/page/index.html.eex`. `PageView` supplies the
   dropdown options and UTC defaults. The year list spans ten years on
   either side of the current year.
2. `POST /` calls `download/2` in `lib/pdf_calendar_web/controllers/page_controller.ex`.
   It passes `params["pcal"]` to `PdfCalendar.Pcal.changeset/2` in
   `lib/pdf_calendar/pcal.ex`. Both fields are required integers. Valid months
   are 1–12 and valid years are 1–2999. Invalid input redisplays the form with errors.
3. For valid input, the controller calls `Pcal.generate_pdf/1` from the external
   `:pcal` dependency. It writes to a random path under `/tmp` and the controller
   sends the file as `<month>_<year>.pdf`.

## Set up and run

- Use an isolated environment for the legacy runtimes in `.tool-versions`.
  The verified combination is Elixir 1.9.4, Erlang/OTP 22.2.7
  and Node.js 13.2.0 (npm 6). Legacy Travis builds used Elixir 1.7.4 and
  OTP 21.2. Check `elixir --version` and `node --version` if setup fails.
- PDF generation runs `pcal` to produce PostScript and Ghostscript's `ps2pdf`
  to convert it to PDF. Install both system packages (on Debian/Ubuntu,
  `sudo apt-get install pcal ghostscript`). Check that the generator,
  converter and PDF reader are available with
  `command -v pcal && command -v ps2pdf && command -v gs`.
- Install Git for the `:pcal` dependency and, on Linux, `inotify-tools` for
  live reload. On a fresh Mix installation, run `mix local.hex` and
  `mix local.rebar` once.

Fetch Mix dependencies first. The formatter imports Phoenix, and
`assets/package.json` resolves `phoenix` and `phoenix_html` from `../deps/`.

```sh
mix deps.get
(cd assets && npm install)
mix phx.server
```

Open <http://localhost:4000>. Phoenix starts the webpack watcher in development.
Edit frontend sources in `assets/`. Keep generated files in `priv/static/`,
`_build/`, `deps/` and `assets/node_modules/` out of commits.

## Verify changes

Run the relevant ExUnit test file for a focused check.

```sh
# Month and year validation
mix test test/pdf_calendar/pcal_test.exs
# Calendar controller
mix test test/pdf_calendar_web/controllers/page_controller_test.exs
```

For a manual download check, submit the form for March of the current year.
Check that `3_<year>.pdf` opens and shows the selected month and year.

Run these checks before submitting code changes. Use `mix test --cover`
in place of `mix test` to see coverage by module and generate HTML in `cover/`.

```sh
mix format --check-formatted
mix credo --strict
mix test
```

- When `mix.exs` defines the `security` alias, run `mix security` and review
  the Sobelow findings. See `docs/security.md` for the deployment checks.
- For branches with `tools/lint/package.json`, use Node.js 22 for Biome.
  Run `npm ci --prefix tools/lint --ignore-scripts` followed by
  `npm run lint --prefix tools/lint`. Keep Node.js 13 for the webpack build.
