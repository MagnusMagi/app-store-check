<p align="center">
  <img src="assets/banner.svg" alt="app-store-check: find App Store rejection risks in your code before App Review does, inside Claude Code" width="100%">
</p>

<p align="center">
  <img alt="Claude Code skill" src="https://img.shields.io/badge/Claude%20Code-skill-7c3aed.svg">
  <img alt="97 checks" src="https://img.shields.io/badge/checks-97-38bdf8.svg">
  <img alt="Guidelines: October 16, 2026" src="https://img.shields.io/badge/guidelines-Oct%2016%2C%202026-818cf8.svg">
  <img alt="iOS, iPadOS, macOS" src="https://img.shields.io/badge/platform-iOS%20%7C%20iPadOS%20%7C%20macOS-0f172a.svg">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-green.svg"></a>
  <img alt="Report-only" src="https://img.shields.io/badge/mode-report--only-34d399.svg">
</p>

<h3 align="center">Your build uploads. But will it pass <i>App Review</i>?</h3>

<p align="center">
  One command checks an app against Apple's App Review Guidelines and upload requirements.<br>
  Every problem comes with the guideline number, a <code>file:line</code> and the smallest fix.
</p>

---

**Contents:** [Features](#features) · [Quick start](#quick-start) · [How it works](#how-it-works) · [What it checks](#what-it-checks) ·
[Output](#output) · [Rejected already?](#rejected-already) · [Limits](#limits) · [Maintenance](#maintenance) ·
[Contributing](#contributing) · [Sources](#sources) · [License](#license)

## Features

- 📜 **Live guideline text.** Each run downloads Apple's current guidelines, upload requirements and news headlines, compares the date with the checklist, and checks anything that changed against the live text.
- 🔎 **Evidence for every verdict.** A pass needs a `file:line`. A failure is confirmed by opening the line and reading the full guideline before it reaches the report.
- 🧭 **Knows your app first.** It profiles the app (accounts, purchases, AI, user content, permissions, web views) and marks rules that don't apply as ➖.
- 📚 **Libraries vs. Info.plist.** A bundled script matches the permission APIs referenced by your libraries, or by a built `.app`, with your purpose strings. Apple asks for the string even if your app never uses the API (ITMS-90683).
- ⚡ **Parallel.** Four read-only Explore agents on Sonnet, one per checklist section. Small projects are scanned without agents.
- 👤 **Honest about App Store Connect.** What code can't show (privacy labels, demo account, age rating, screenshots) becomes a to-do list for you, never a silent ✅.
- 📝 **Notes for Review draft.** An English draft to finish and paste into App Store Connect, under the headings App Review asks for in a Guideline 2.1 "Information Needed" message (purpose, setup, external services, regions, regulated content, IAP), with a blank for the demo account, plus a step list for the screen recording on a device. Paste an "Information Needed" message and it answers that too.
- 📮 **Rejection mode.** Paste Apple's message and get the cause in your code, the fix and a reply draft.
- 🌍 **In your language.** Ask in any language and the report comes back in it. Text meant for Apple stays in English.
- 🛡️ **Report-only.** It doesn't change app code. It writes one report file, then asks what you want to fix.

Works on native Swift/Objective-C, React Native, Expo (including projects without an `ios/` folder) and Flutter. Not for Google Play.

## Quick start

### Option 1: install as a Claude Code plugin (recommended)

Inside Claude Code:

```text
/plugin marketplace add MagnusMagi/app-store-check
/plugin install app-store-check@app-store-check
```

### Option 2: install as a plain skill

```bash
git clone https://github.com/MagnusMagi/app-store-check.git
mkdir -p ~/.claude/skills
cp -r app-store-check/skills/app-store-check ~/.claude/skills/
```

For one project only, copy it into `<project>/.claude/skills/` instead.

### Run it

Open Claude Code in your app's folder and type:

```text
/app-store-check
```

(Installed as a plugin, the command is `/app-store-check:app-store-check`.) Plain requests work too, in any language:

| You say | What happens |
|---|---|
| "Check this app against the App Store guidelines" | Full scan |
| "Would Apple reject this?" | Full scan |
| "Does our account deletion flow meet the rules?" | The skill's account deletion rules are used to answer |
| *(paste a rejection message)* | Rejection mode, no full scan |

**Needs:** Claude Code and an internet connection. Refreshing the guidelines uses `curl`, plus `textutil` on macOS. If the download fails, the scan continues with the bundled checklist and the report says so.

## How it works

```mermaid
flowchart LR
    A["/app-store-check"] --> B["1 · Refresh<br/>live guidelines and<br/>upload requirements"]
    B --> C["2 · App profile<br/>framework, accounts,<br/>IAP, AI, permissions"]
    C --> D1["A · Technical"]
    C --> D2["B · Payments"]
    C --> D3["C · Privacy"]
    C --> D4["D · Content"]
    D1 --> E["4 · Verify<br/>reopen each ❌<br/>and serious ⚠️"]
    D2 --> E
    D3 --> E
    D4 --> E
    E --> F["5 · Report<br/>terminal summary and<br/>docs/app-store-check.md"]
```

If the project has a [graphify](https://github.com/Graphify-Labs/graphify) graph (`graphify-out/graph.json`), the agents query it before opening files.

## What it checks

97 checks in four sections. The full list, with what to look for in code, is in [`checklist.md`](skills/app-store-check/checklist.md).

| Section | Checks | Guidelines | Examples |
|---|:-:|---|---|
| **A · Completeness and technical** | 28 | 2.1, 2.2, 2.4, 2.5, upload requirements | Xcode/SDK version, privacy manifest, libraries vs. Info.plist, placeholder content, review access, private APIs, code push, background modes, session recording, hidden features |
| **B · Payments and business** | 17 | 3.1, 3.2, 4.9, 4.10, 5.6 | IAP for digital content, restore button, external payment links, subscription terms, physical goods, rating prompts |
| **C · Privacy, accounts and data** | 21 | 1.3, 1.6, 4.8, 5.1 | Privacy policy vs. actual SDKs, permission texts, account deletion, Apple token revocation, consent for third-party AI, ATT, login options |
| **D · Content, design and metadata** | 31 | 1.1, 1.2, 1.4, 1.5, 1.7, 2.3, 4.1–4.7, 5.2–5.5 | User content moderation, support contact, medical claims, app name, mentions of other platforms, web wrappers, spam, push, licensing |

It also covers recent changes such as hidden features (2.5.19), creative assets (2.3.14) and the age rating declarations due January 12, 2027.

## Output

| Status | Meaning |
|:-:|---|
| ✅ | Seen to be met in code, with evidence |
| ❌ | Breaks a guideline, with evidence |
| ⚠️ | Risky, partial, or not verifiable from code (the report says which) |
| 👤 | Only you can check it, on a device or in App Store Connect |
| ➖ | Doesn't apply to this app, with a short reason |

The terminal shows the verdict, blockers, risks and your to-do list. The full table and the Notes for Review draft go to
`<project>/docs/app-store-check.md`; a later run summarizes what changed and replaces the file.

<details>
<summary><b>Example report</b> (invented app)</summary>

```text
2 blockers before you submit.
Guidelines: October 16, 2026    ✅ 31   ❌ 2   ⚠️ 6   👤 13   ➖ 36

Blockers
1. ❌ 5.1.1(v) Account deletion
   Problem: users can sign up, but Settings only offers "Deactivate".
   Evidence: src/screens/Settings.tsx:142
   Fix: add an in-app delete action that also removes the server data.
2. ❌ 5.1.2(i) Third-party AI
   Problem: chat text is sent to an AI provider without naming it or asking first.
   Evidence: server/chat.ts:37, no consent screen found
   Fix: name the provider and ask for permission before the first message.

Risks
3. ⚠️ 2.3.10 Other platforms: "Google Play" appears in a visible help text.
   Evidence: src/i18n/en.json:88

For you to check
- App Privacy answers match the SDK list in the report
- Demo account works and the backend stays up during review

Full table: docs/app-store-check.md
Which of these should I fix?
```

</details>

## Rejected already?

Paste the message from App Review into Claude Code. The skill skips the full scan and:

1. reads the full text of the guidelines Apple cited,
2. finds the cause in your code,
3. proposes the fix and a short English reply,
4. explains how to appeal if the rejection looks wrong.

## Limits

- **It doesn't guarantee approval.** People review apps, and some rules depend on judgment.
- **It reads code and config.** It doesn't run the app, so crashes, layout on iPad and the live backend still need a test on a device.
- **It can't see App Store Connect.** Those items are marked 👤.
- **It isn't legal advice.** `checklist.md` is a summary; Apple's text is what counts.
- **It is new.** The full scan has been tried on one real Expo app and one small sample app so far. Native, Flutter and rejection mode haven't been tried on a real case.

## Maintenance

```text
app-store-check/
├── .claude-plugin/           plugin and marketplace manifests
├── assets/                   README banner
├── skills/app-store-check/
│   ├── SKILL.md              the steps, status rules and report format
│   ├── checklist.md          97 checks in sections A–D, plus Apple links
│   └── scripts/plist-scan.sh libraries' permission APIs vs. Info.plist
├── tests/                    self-check for plist-scan.sh
├── LICENSE
└── README.md
```

When a report says the checklist is out of date:

1. Read the "Updated App Review Guidelines" post on [Apple Developer News](https://developer.apple.com/news/).
2. Edit the affected lines in `checklist.md` and its date.
3. Update the date in step 1 of `SKILL.md`, the badge in this README, and `version` in `.claude-plugin/plugin.json`. If you added or removed items, also update the counts in this README, the banner and `plugin.json`; the test checks the totals.

To add your own rules, put lines in the matching section as **rule** → *Look for:* what to search for. To change cost or depth, change `model: "sonnet"` in step 3 of `SKILL.md`.

## Contributing

Issues and pull requests are welcome, especially:

- guideline changes the checklist has missed (please link Apple's page),
- false ❌ or ✅ results, with the framework and the evidence line,
- results from native, Flutter and macOS apps, and from real rejection messages.

Please remove private code, keys and account details from anything you post. Before opening a pull request, run
`claude plugin validate .` and `bash tests/plist-scan.test.sh` in the repo root.

## Sources

Everything in the checklist comes from Apple's own pages, read on December 23, 2026:

- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) and [all App Store guidelines](https://developer.apple.com/app-store/guidelines/)
- [App Review and common rejection reasons](https://developer.apple.com/distribute/app-review/)
- [Upcoming requirements](https://developer.apple.com/support/upcoming-requirements/)
- [Account deletion](https://developer.apple.com/support/offering-account-deletion-in-your-app) · [App privacy details](https://developer.apple.com/app-store/app-privacy-details/) · [Subscriptions](https://developer.apple.com/app-store/subscriptions/)
- [Purpose strings](https://developer.apple.com/help/app-review/guideline-reference/5-1-1-purpose-strings) and [requesting access to protected resources](https://developer.apple.com/documentation/uikit/requesting-access-to-protected-resources)
- [Required-reason APIs](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api) · [Third-party SDK requirements](https://developer.apple.com/support/third-party-SDK-requirements/)

Not affiliated with or endorsed by Apple. App Store, iOS, iPadOS and macOS are trademarks of Apple Inc.

## License

[MIT](LICENSE)
