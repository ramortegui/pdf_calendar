# Frontend lint

Use Node.js 22 for this check. From the repository root, run the same commands
as the Frontend lint workflow.

```sh
npm ci --prefix tools/lint --ignore-scripts
npm run lint --prefix tools/lint
```

The separate lockfile pins Biome without installing or changing the Phoenix
asset dependencies. Warnings and errors fail the check. The root
`biome.json` includes application JavaScript, webpack configuration, and CSS.
It skips the bundled Phoenix stylesheet and generated assets.

Keep `require('path')` in the webpack configuration. The application's pinned
Node.js 13 runtime predates support for `require('node:path')`.
