---
trigger: glob
globs: "ui/**/*.ts, ui/**/*.tsx, ui/**/*.css, ui/package.json"
---
- Run `cd ui && npx tsc --noEmit` on every TypeScript/React change; run `cd ui && npm run build` when verifying production bundles.
- Never read `ui/node_modules/`, `ui/dist/`, `ui/package-lock.json`, or minified `*.min.js`/`*.min.css` assets.
- Use `agent-browser` (`snapshot -i`, `@e` refs) rather than Playwright MCP for interactive UI verification against your local dev or preview server.
