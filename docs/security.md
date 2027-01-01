# Phoenix security checks

Run `mix security` from the repository root after `mix deps.get`. The alias
runs Sobelow with a nonzero exit status for high-confidence findings.
Review lower-confidence findings in the output too. No findings are skipped.

## Deployment

The production endpoint listens on loopback behind a local HTTPS reverse proxy.
The proxy must overwrite `X-Forwarded-Proto` with the original connection scheme
and preserve the public host. The endpoint uses this header to decide whether
to redirect HTTP to HTTPS. Set `PHX_HOST` to the public hostname without a
scheme or port. Use a private, persistent `SECRET_KEY_BASE` from your deployment
environment. Never commit it.

## Calendar generation

`PdfCalendar.Pcal` passes the validated integers as separate command arguments.
The executable names are fixed. Temporary paths come from the system temp
directory and a random identifier. Keep user input out of file paths and shell
commands. The converter returns the PDF on stdout, and the generator removes
its private directory even if conversion fails.

Sobelow may flag these operations and the content security policy supplied
through a module attribute. The browser pipeline sets the policy in
`lib/pdf_calendar_web/router.ex`. The security header test checks the rendered
response. Only development live reload needs inline styles.
