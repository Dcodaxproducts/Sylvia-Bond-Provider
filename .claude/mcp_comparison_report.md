# Figma MCP Server Comparison Report

**Test Date:** 2026-04-01
**Test Node:** `904:4179` (User Settings Screen)
**File:** `HCkKLAc9UrnVJ82Owm4IVC`
**Target Stack:** Dart / Flutter

---

## Overview

| Metric | Local Desktop MCP | Anthropic Cloud MCP |
|--------|-------------------|---------------------|
| **Server** | Figma Dev Mode MCP v1.0.0 | Anthropic-hosted Figma MCP |
| **Address** | `localhost:3845` | `api.figma.com` via Anthropic cloud |
| **Auth** | Figma Desktop login (implicit) | OAuth token (browser consent) |
| **Protocol** | SSE (Server-Sent Events) | Claude tool call (internal) |
| **Requires fileKey?** | No (reads from open canvas) | Yes (must extract from URL) |
| **Requires Figma Desktop?** | Yes | No |

---

## Response Structure

| Metric | Local Desktop MCP | Anthropic Cloud MCP |
|--------|-------------------|---------------------|
| **Total response size** | 20,622 chars (6 text blocks) | ~18,500 chars (single merged response) |
| **Code block size** | 18,269 chars | ~17,800 chars |
| **Style metadata** | 1,104 chars (separate block) | ~1,100 chars (inline) |
| **Instruction blocks** | 4 separate blocks | Merged into main response |
| **Screenshot included** | No (says "call get_screenshot after") | Yes (can include, excluded in this test) |
| **Asset URLs** | `localhost:3845/assets/...` (local) | `figma.com/api/mcp/asset/...` (remote, 7-day expiry) |

---

## Code Quality Comparison

### Identical Across Both:
- Same React + Tailwind output format
- Same component structure (`VuesaxLinearArrowRight`, `Toggle`, main `Component`)
- Same CSS class patterns and Tailwind utilities
- Same `data-node-id` attributes on all elements
- Same design token references (`--heading`, `--hint`, `--border-color`, `--bg/soft-200`)
- Same font references (`Poppins:Medium`, `Poppins:SemiBold`, `Poppins:Regular`)
- Same layout structure (flex columns, gap-20, px-24)

### Where LOCAL Desktop MCP Leads:

| Feature | Local | Cloud | Impact |
|---------|-------|-------|--------|
| **Toggle states** | 4 states: Default, Hover, Pressed, **Disabled** | 3 states: Default, Hover, Pressed | Local captures more interactive states from the component variants |
| **Asset access** | Instant (`localhost`, no expiry) | Remote (7-day expiry URL) | Local assets load faster during development, never expire |
| **No fileKey needed** | Reads from open Figma file directly | Must parse URL for fileKey | Local is more ergonomic, less error-prone |
| **Screenshot prompt** | Explicit separate step (calls `get_screenshot`) | Built-in (can include in same call) | Local gives you control; Cloud is more convenient |
| **Separate metadata** | Styles in their own block (1,104 chars) | Styles merged into response | Local's separation makes it easier to parse programmatically |
| **Localhost assets** | SVGs served as local files | SVGs as remote URLs | Local allows offline development, inspecting raw SVG files |

### Where CLOUD Anthropic MCP Leads:

| Feature | Cloud | Local | Impact |
|---------|-------|-------|--------|
| **No desktop app needed** | Works with just a browser OAuth | Requires Figma Desktop running | Cloud is more portable (CI/CD, remote dev, etc.) |
| **Screenshot in same call** | Can include screenshot in one API call | Requires separate `get_screenshot` call | Cloud saves a round-trip |
| **Asset persistence** | URLs work for 7 days from anywhere | Only works while Figma Desktop runs | Cloud assets accessible from any machine |
| **Single response** | Everything merged into one response | Split into 6 separate content blocks | Simpler for the AI model to consume |
| **Cross-machine access** | Works from any device with OAuth | Only works on the machine running Figma | Cloud enables collaboration |

---

## Design Token Extraction (Identical)

Both servers returned the exact same design tokens:

```
Foundation/Grey/grey-900: #1D1D1D
stroke: #F3F5F6
Description color: #888888
Toggle active: #8429A5
Toggle bg (off): var(--bg/soft-200, #E2E4E9)
```

Both included the same shadow/effect definitions for toggle states.

---

## Where Each BREAKS

### Local Desktop MCP Breaks When:

| Scenario | What Happens |
|----------|--------------|
| **Figma Desktop closed** | Server stops, all tools fail, `localhost:3845` unreachable |
| **File not open in Figma** | Can only access currently open file(s) |
| **Remote/CI environment** | Cannot run - requires desktop GUI app |
| **Team collaboration** | Each developer needs Figma Desktop running locally |
| **Asset sharing** | `localhost` URLs don't work for anyone else |
| **Large files** | Desktop app memory limits may affect response |
| **Multiple files** | Must have each file open in Figma Desktop |

### Cloud Anthropic MCP Breaks When:

| Scenario | What Happens |
|----------|--------------|
| **No internet** | Cannot reach Anthropic servers or Figma API |
| **OAuth token expired** | Must re-authenticate via browser |
| **Missing fileKey** | Must always provide fileKey (extra parsing step) |
| **Figma API rate limits** | May throttle during heavy usage |
| **Asset URLs expire** | After 7 days, asset URLs return 404 |
| **Large node trees** | API may truncate or refuse if output is too large |
| **Private/enterprise Figma** | May have access restrictions depending on Figma plan |

---

## Practical Recommendation for This Project

### For YOUR daily Flutter development workflow:

```
WINNER: Local Desktop MCP + Claude Code (Opus 4.6)

Why:
1. You already have Figma Desktop running (it's open right now)
2. Assets load instantly from localhost (faster iteration)
3. No fileKey parsing needed (less friction)
4. Extra component states (Disabled) give richer implementation hints
5. Offline-friendly (no dependency on Figma cloud API during coding)
```

### For CI/CD, code reviews, or team sharing:

```
WINNER: Cloud Anthropic MCP

Why:
1. No desktop dependency
2. Works from any machine with OAuth
3. Asset URLs shareable (for 7 days)
4. Better for automated pipelines
```

### Best Setup (what you have now):

```
BOTH configured in .claude/settings.local.json

Local MCP  → Use for active design-to-code work (richer data, faster)
Cloud MCP  → Fallback when Figma Desktop isn't running, or for sharing
```

---

## Head-to-Head Verdict

| Category | Winner | Score |
|----------|--------|-------|
| **Code output quality** | TIE | Both produce identical React+Tailwind |
| **Component variant detail** | LOCAL | Extra "Disabled" state detected |
| **Design token extraction** | TIE | Identical tokens |
| **Asset handling** | LOCAL | Instant, no expiry, inspectable |
| **Convenience (no fileKey)** | LOCAL | Auto-reads open file |
| **Portability** | CLOUD | Works anywhere with internet |
| **Screenshot integration** | CLOUD | Built into single call |
| **Offline capability** | LOCAL | Fully offline-capable |
| **Team/CI usage** | CLOUD | No desktop dependency |
| **Response format** | TIE | Minor structural differences |

### Final Score: LOCAL 4 - CLOUD 2 - TIE 3

**For a solo developer with Figma Desktop open (your case): Local MCP wins.**
**For a team or automated pipeline: Cloud MCP wins.**
**Having both: Best of both worlds.**

---

## Config Reference

Your current `.claude/settings.local.json` now has both configured:

```json
{
  "mcpServers": {
    "figma-desktop": {
      "type": "sse",
      "url": "http://localhost:3845/sse"
    }
  }
}
```

Cloud MCP is built-in to Claude Code (no config needed - uses `mcp__claude_ai_Figma__*` tools).
