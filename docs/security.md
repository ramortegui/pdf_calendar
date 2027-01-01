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

### Before rollout

Run the following from the release directory as the service account with the
same environment the service will use. This loads the runtime configuration
without opening a port. It checks the hostname, port range, minimum 64-byte
secret and availability of `pcal`, `ps2pdf` and `gs`.

```sh
bin/pdf_calendar eval 'IO.puts("Release configuration OK")'
```

Verify that the service uses a persistent secret from the deployment secret
store across restarts. The command cannot verify persistence. Never log the
secret, session cookies or CSRF tokens.

For nginx, the HTTPS server should forward requests like this. Match the
upstream port to `PORT` (default 4001). Configure the public HTTP listener
to redirect to the same host over HTTPS.

```nginx
location / {
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_pass http://127.0.0.1:4001;
}
```

### Check the public endpoint

From a trusted client with the repository checkout, Bash, curl and Ghostscript,
run the following against the deployed hostname. No application secrets are
needed on the client.

```sh
scripts/verify-calendar calendar.example.org
```

The check expects one HTTP redirect to the same host over HTTPS. It verifies
the TLS certificate, loads the form and its CSS and JavaScript, and submits
the form with the session cookie and CSRF token. It checks the attachment
name and reads the March heading for the current UTC year from the PDF.
Record the environment, deployed commit, results and any blockers in
[issue #42](https://github.com/ramortegui/pdf_calendar/issues/42).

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
