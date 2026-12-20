## Web

To check a page while developing a web app, such as its rendered DOM, text or a screenshot, use `obscura` instead of the Playwright or Chrome DevTools MCP, and keep the Chrome DevTools MCP for Lighthouse audits and performance traces. Obscura blocks localhost and private addresses by default, so pass `--allow-private-network` for a locally served page.
