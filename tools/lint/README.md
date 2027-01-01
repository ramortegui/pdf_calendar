# Frontend lint

Use the Node.js version pinned in `.tool-versions`. From the repository root,
run the same commands as the Frontend lint workflow.

```sh
npm ci --prefix tools/lint --ignore-scripts
npm run lint --prefix tools/lint
```

The separate lockfile pins Biome without installing or changing the Phoenix
asset dependencies. Warnings and errors fail the check. The root
`biome.json` includes application JavaScript, webpack configuration, and CSS.
It skips the bundled Phoenix stylesheet and generated assets.
