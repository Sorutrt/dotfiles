---
name: kitesurf
description: Use Cloudflare Kitesurf for stateless agent browsing.
version: 0.1.0
author: sorutrt, Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [browser, cloudflare, cdp, mcp, automation]
    related_skills: []
---

# Kitesurf

Use Cloudflare Kitesurf as a lightweight, isolated browser engine for short-lived AI-agent tasks. Prefer it when page compatibility matters less than reducing CPU and memory; keep Chromium for full browser compatibility and persistent sessions.

Official documentation: <https://developers.cloudflare.com/browser-run/kitesurf/>

## When to Use

Use Kitesurf for:

- one-shot HTML extraction, screenshots, and PDFs through Browser Run Quick Actions;
- short, bursty browser automation through CDP;
- AI-agent browsing that benefits from stateless, per-task isolation;
- sites known to work without pixel-perfect Chromium rendering.

Do not use Kitesurf when the task requires:

- video playback or WebGL;
- bot-challenge negotiation using real TLS fingerprints;
- long-running authenticated sessions or persistent browser state;
- pixel-perfect Chromium output.

Use Browser Run's default Chromium browser for those cases.

## Prerequisites

Obtain these values outside the repository:

- `CLOUDFLARE_ACCOUNT_ID`: the Cloudflare account ID;
- `CLOUDFLARE_API_TOKEN`: a custom API token with `Browser Rendering - Edit` permission.

Never commit either value. Read them from the process environment or a user-local secret store, and avoid commands that print request headers or expanded tokens.

Using Kitesurf through MCP also requires Node.js 20.19 or newer and an MCP client that can start a local stdio server.

Kitesurf is a Cloudflare Browser Run service, not a local desktop browser package. There is nothing named `kitesurf` to install from the operating-system package manager.

## Connection Methods

### Quick Actions

Add `browser=kitesurf` to a Browser Run Quick Action endpoint. For example, take a screenshot with `terminal` using environment variables:

```sh
curl --fail-with-body -X POST \
  "https://api.cloudflare.com/client/v4/accounts/${CLOUDFLARE_ACCOUNT_ID}/browser-run/screenshot?browser=kitesurf" \
  -H "Authorization: Bearer ${CLOUDFLARE_API_TOKEN}" \
  -H 'Content-Type: application/json' \
  --data '{"url":"https://example.com"}' \
  --output screenshot.png
```

Choose the matching Quick Action for HTML or PDF output rather than driving CDP when one request can complete the task.

### CDP

Existing Puppeteer, Playwright, and `chrome-remote-interface` clients can opt in by connecting to:

```text
wss://api.cloudflare.com/client/v4/accounts/<ACCOUNT_ID>/browser-run/devtools/browser?browser=kitesurf
```

Send the API token in the `Authorization: Bearer <API_TOKEN>` WebSocket header. Keep this endpoint distinct from the default Browser Run endpoint so fallback to Chromium is explicit.

### MCP client

For an MCP client that supports local stdio servers, configure `chrome-devtools-mcp` with the Kitesurf CDP endpoint and authorization header. Cloudflare's official schematic configuration is:

```json
{
  "mcp": {
    "kitesurf": {
      "type": "local",
      "command": [
        "npx",
        "-y",
        "chrome-devtools-mcp@latest",
        "--wsEndpoint=wss://api.cloudflare.com/client/v4/accounts/<ACCOUNT_ID>/browser-run/devtools/browser?browser=kitesurf",
        "--wsHeaders={\"Authorization\":\"Bearer <API_TOKEN>\"}"
      ],
      "enabled": true
    }
  }
}
```

This example is not safe to copy and fill into a tracked or shared file. The `command` value is an argument array, so shell-style environment references inside `--wsEndpoint` or `--wsHeaders` are normally passed literally rather than expanded.

Before enabling the server, check the MCP client's current documentation and use one of its supported secret-injection mechanisms:

- a secret reference or runtime template that resolves both values without persisting the token;
- a user-local, untracked launcher that reads the two environment variables and constructs the arguments at process start;
- a user-local generated configuration with restrictive permissions, recreated from a secret store when needed.

Keep the launcher or generated configuration outside repositories. If the client cannot inject the token without storing it in ordinary configuration, do not configure Kitesurf through MCP; use Quick Actions or a direct CDP client that accepts credentials at runtime instead. Also note that `chrome-devtools-mcp` currently receives `--wsHeaders` as a command-line argument, which may expose the token to same-user process inspection on some operating systems.

Adapt the outer configuration keys to the MCP client in use and verify its installed schema. The JSON above uses Cloudflare's OpenCode-style shape; clients such as Codex, Claude, and Cursor use different outer keys.

## Procedure

1. Classify the task against the supported and unsupported cases above. Proceed only when no listed Chromium-only capability is required.
2. Choose Quick Actions for a single artifact or CDP/MCP for multi-step interaction. Record which interface will prove completion.
3. Confirm the account ID and token exist without displaying their values. Stop before making a request if either credential is absent.
4. Run the smallest representative request against the target site. Confirm the response or artifact is valid before scaling out.
5. If rendering or interaction fails, reproduce once with Browser Run's default Chromium engine. Treat a Chromium-only success as a Kitesurf compatibility limitation rather than retrying Kitesurf indefinitely.
6. Report the selected engine, interface, target, and observable result without exposing credentials.

## Pitfalls

- Kitesurf trades lower CPU and memory use for slower wall time and non-pixel-perfect rendering.
- Stateless isolation is intentional; cookies and login state should not be expected to survive a task.
- A successful connection does not prove site compatibility. Validate each new target with a representative action.
- `chrome-devtools-mcp@latest` follows Cloudflare's current example but is not reproducible. Pin a tested version in durable project configuration when stability matters.
- Do not assume MCP argument arrays expand environment variables; confirm the client's documented secret-substitution behavior.
- Do not silently fall back to Chromium when cost or isolation is part of the requirement; report the fallback.

## Verification

For Quick Actions, verify the HTTP request succeeds and inspect the resulting HTML, image, or PDF. For CDP/MCP, verify connection establishment and one target-specific action such as reading the page title or capturing a screenshot. A complete report identifies any Chromium fallback and any Kitesurf feature gap encountered.
