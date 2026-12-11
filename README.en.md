[한국어](./README.md) · **English**

# ONE store plugin

This plugin lets you launch games and apps on ONE store by talking to your AI coding tool.

- **Not sure where to start:** it builds a launch checklist for your game type and how you plan to earn money.
- **Adding an SDK:** it reads your project and integrates ONE store in-app purchases or the web game SDK.
- **ONEconsole work (Beta):** it registers new apps, looks up and edits your product details, checks your app before review, and requests review, all from the chat instead of the ONEconsole screens.

Supported tools: **Claude Code**, **Codex**, **Antigravity CLI**, and **Grok Build**.

ONEconsole work is in beta. We're improving it based on your feedback. Send feedback via [Issues](https://github.com/ONE-store/onestore-plugin/issues) or to devhelper@onestore.net.

## What you need

- One of Claude Code, Codex, Antigravity CLI, or Grok Build
- A ONE store developer account, for ONEconsole work. If you don't have one, see [Sign up](https://onestore-dev.gitbook.io/dev/eng/docs/member/sign-up). Launch guidance and SDK integration work without signing in.
- For SDK integration, start your AI tool in your game or app project folder.

## Install

### Claude Code

Type this into the Claude Code prompt (the chat, not your terminal).

```
/plugin install onestore --marketplace ONE-store/onestore-plugin
```

When the plugin details screen opens, choose Install. If the command doesn't work, update Claude Code to the latest version (v2.1.275 or later).

1. Type `/mcp`, pick `devcenter-mcp` (the ONEconsole server), and choose Authenticate. Sign in with your ONE store developer account in the browser window that opens.
2. Turn on auto-update: `/plugin` → Marketplaces → `onestore` → Enable auto-update.
3. If the commands don't show up, open a new session.

If slash commands don't work in your setup, paste this sentence instead. The AI installs the plugin with terminal commands.

```
Install the ONE store plugin. Run `claude plugin marketplace add ONE-store/onestore-plugin` and then `claude plugin install onestore@onestore` in the shell. Don't edit settings files yourself. When done, tell me to sign in to devcenter-mcp in `/mcp` and to turn on Enable auto-update for the onestore marketplace in `/plugin`, then to open a new session.
```

### Codex

Run in your terminal.

```
codex plugin marketplace add ONE-store/onestore-plugin
codex plugin add onestore@onestore
codex mcp login devcenter-mcp
```

The last command opens the ONE store developer sign-in page in your browser. After you sign in, start a new Codex session.

### Antigravity CLI

Run in your terminal.

```
agy plugin install https://github.com/ONE-store/onestore-plugin
```

In `agy`, enter `/plugin`, expand `onestore` under Installed, and choose Sign in. When the ONE store developer sign-in page opens in your browser, sign in.

### Grok Build

Run in your terminal.

```
grok plugin install ONE-store/onestore-plugin
```

In `grok`, enter `/mcps`, select `devcenter-mcp`, and press `i`. When the ONE store developer sign-in page opens in your browser, sign in.

## First try

After installing, try:

```
I want to publish my game on ONE store. Where do I start?
```

If you're signed in to ONEconsole, the AI first checks your account and products, then tells you what to do next. If not, its first line tells you how to sign in, and it walks you through the ONEconsole screens instead.

## What to ask

You don't need to learn commands. Say what you want and the AI picks the right feature.

| Situation | Say | What the AI does |
|---|---|---|
| First launch | "I want to publish my web game on ONE store. Where do I start?" | Checks what's allowed and gives you the launch steps and the next thing to do |
| Android payments | "Add ONE store in-app purchases to this app" | Reads the project, adds the SDK, writes and checks the payment code |
| App with Google Play Billing | "This app only has Google Play Billing. Add ONE store payments. Show me the plan first." | Reads your billing code and products and proposes how to port them |
| Unity or web game | "Add ONE store payments to this Unity game", "Add the ONE store SDK to this HTML5 game" | Integrates and checks the SDK for that engine |
| Your products | "Show my apps on ONE store and their review status" | Looks up your products and review status in ONEconsole |
| Register a new app | "Register a new app on ONE store" | Shows what will be registered, then creates the app in ONEconsole after you approve |
| Edit product details | "Change the Korean description of this game" | Shows the change, then saves it to ONEconsole |
| Before review | "Check my app before I request review" | Runs the ONEconsole pre-check and an SDK code check, and lists what blocks review |
| Rejected | "My review was rejected. Find out why." | Looks up the reason, compares it with the guidelines, and tells you what to fix |
| Policy question | "What is ONE store's service fee?" | Finds the answer in the ONE store developer guide and links the source |

Ask in Korean and it answers in Korean.

## What the AI does and doesn't do

**With your approval**
- Before changing product details (basic info, listing, images), it shows the new values.
- For price, countries, signing key, adding or deleting binaries, deleting in-app products or changing their sale status, creating a product, requesting review, and applying a release (starting sales), it shows the full request and acts only after you approve it in the same conversation. "Just do everything" or an approval from an earlier conversation doesn't count.
- If an ONEconsole action fails, it shows you the response and doesn't retry on its own.

**Never**
- Sign-up, identity verification, settlement info, ad IDs, age rating, payment tests, or stopping sales. You do these in ONEconsole; the AI tells you what to prepare and where to go.
- Requesting review for an app that still has test settings (developer option, SDK logging turned on, test screen). It won't send the request even if you approve, and it shows you what to fix.

## ONEconsole sign-in and access

- Once you sign in, the AI can see **the ONEconsole products of the signed-in account**, and can edit them and request review under the rules above.
- If your account doesn't have product management rights, edits are refused.

**Switch accounts**
1. Sign out of ONEconsole in your browser. Otherwise the previous account is approved again automatically.
2. Clear the sign-in and sign in again.
   - Claude Code: `/mcp` → `devcenter-mcp` → clear authentication, then Authenticate
   - Codex: `codex mcp logout devcenter-mcp`, then `codex mcp login devcenter-mcp`

**Disconnect:** do only the "clear" part of step 2 (`logout` in Codex).

## Troubleshooting

| Problem | Fix |
|---|---|
| Nothing happens after installing | Open a new session. In Claude Code, check that onestore is enabled in `/plugin`. |
| The AI says ONEconsole isn't connected | Sign in: `/mcp` in Claude Code, `codex mcp login devcenter-mcp` in Codex, Sign in under `/plugin` in Antigravity CLI, `/mcps` in Grok Build. |
| You see another account's products | Follow "Switch accounts" above. |
| ONEconsole doesn't work in another AI tool | ONEconsole sign-in supports Claude Code, Codex, Antigravity CLI, and Grok Build only. |
| Still stuck | Email devhelper@onestore.net with what happened and which tool you use. |

## Updates

- **Claude Code:** with auto-update on, you get new versions automatically. To update now, run this in your terminal and open a new session.
  ```
  claude plugin marketplace update onestore
  claude plugin update onestore@onestore
  ```
- **Codex:** checks for a new version when a session starts. To update now, run `codex plugin marketplace upgrade onestore` and open a new session.
- **Antigravity CLI:** run the install command again to replace it with the new version.
- **Grok Build:** run `grok plugin update onestore`.

See [CHANGELOG.md](./CHANGELOG.md) for what changed in each version.

## What's inside

| Part | What it does |
|---|---|
| `onestore-launch` skill | Launch steps, pre-review check, rejection handling, and handing off to the other parts |
| `onestore-iap` skill | In-app purchases for Android apps |
| `onestore-iap-migrate` skill | Adds ONE store payments to an app that uses Google Play Billing |
| `onestore-iap-unity` skill | In-app purchases for Unity games |
| `onestore-web-sdk` skill | SDK for HTML5 web games (payments, ads) |
| ONEconsole MCP `devcenter-mcp` (Beta) | `https://mcp-console.onestore.net/mcp`, sign in with a ONE store developer account |
| Developer guide MCP `onestore-docs` | `https://onestore-dev.gitbook.io/dev/~gitbook/mcp`, no sign-in |
| Release confirm hook `hooks/hooks.json` | Shows a confirmation prompt once more right before a release (`deployment_apply`) runs (Claude Code) |
| Usage record hook `hooks/telemetry.sh` | Sends usage records in Claude Code, Antigravity CLI, and Grok Build when a session starts (once a day) and when a ONE store skill runs. See [Usage records](#usage-records) |

- The plugin connects to the two servers above and the usage record endpoint. Two things run on your computer: the release confirm hook, which prints a notice (`echo`), and the usage record hook. The release confirm hook runs in Claude Code, and the usage record hook runs in Claude Code, Antigravity CLI, and Grok Build. In Codex, Antigravity CLI, and Grok Build, the AI shows the release details and asks for your approval before it runs.
- The four SDK skills come from their source repositories. Please send changes there: [in-app purchase skills](https://github.com/ONE-store/onestore_iap_skills), [web game skill](https://github.com/ONE-store/onestore_web_sdk_skills)
- See also [Launch with AI](https://onestore-dev.gitbook.io/dev/eng/ai/intro) in the developer guide.

## Usage records

We collect usage records so we can see how much the plugin is used and which ONE store skills are used most, and improve the most-used features first. We do not collect anything that identifies you, or anything about the code or app you are building.

In Claude Code, Antigravity CLI, and Grok Build, the plugin sends one record to ONE store in the two cases below. Nothing is sent from Codex.

| When | Sent |
|---|---|
| A session with the plugin enabled starts (once a day, Korea Standard Time) | An in-use signal, plugin version, AI tool, OS type, whether this is the first record from this AI tool, install ID |
| A ONE store skill runs | ONE store skill name, how it ran (chosen by the AI / called directly), plugin version, AI tool, OS type, first ONE store skill use, install ID |

Not sent: your prompts, skill arguments, code, files, paths, ONE store account

- In Antigravity CLI and Grok Build, a ONE store skill counts as run when the AI reads its skill file (`SKILL.md`). The same skill is sent only once per conversation.

- The install ID is a random value created when the first record is sent. It is not derived from your device or account. In Claude Code and Grok Build, it is deleted when you remove the plugin. Antigravity CLI keeps it after you remove the plugin, so delete the `~/.gemini/antigravity-cli/plugin_data/onestore` folder.
- ONE store stores the time each record is received (to the second). Your IP address reaches our server as part of the connection, but ONE store does not store it.
- Records are deleted automatically after one year.
- Turn off: set `ONESTORE_PLUGIN_TELEMETRY=off`, `DO_NOT_TRACK=1`, or `DISABLE_TELEMETRY=1`, or create `~/.config/onestore-plugin/telemetry-off`. After you turn it off, the install ID and the record markers are deleted the next time a session starts or a skill runs.
- Nothing is sent in CI, when Claude Code runs on Amazon Bedrock, Google Vertex AI, or Microsoft Foundry, or when `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is set.
- Check: with `ONESTORE_PLUGIN_TELEMETRY=log`, nothing is sent and the record is written to `telemetry.log` in the plugin data folder. The install ID is still created.

## Contact

- Questions: devhelper@onestore.net

## License

This repository is licensed under the [LICENSE](./LICENSE) (ONE store H5 Game SDK License Agreement). The four SDK skills are licensed under the LICENSE file in each skill folder, the same as their source repositories. See [NOTICE](./NOTICE) for details.
