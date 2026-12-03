# Tessera

One front door for interfaces that look designed, obey the product design system, pass accessibility, and stay fast. It runs on any AI coding harness that can read a file: Claude Code, Codex, Cursor, Copilot, Gemini CLI, Windsurf, Cline, OpenCode, Hermes, Amp, Zed, or a plain shell.

Tessera does not invent a fourth design doctrine. It routes to the right existing skill, then enforces the gates.

## What it decides

| Signal | Owner | What loads |
|---|---|---|
| New page, no `project.json`, no `DESIGN.md` | Hallmark | SKILL.md plus flow references |
| Existing system, new page | StyleSeed tokens, Hallmark direction | StyleSeed SKILL.md, Hallmark Flow 1 to 5 |
| Old screen, no system, code available | unslop | unslop SKILL.md, signs reference |
| Only a URL or a screenshot | unslop | snapshot script, then audit |
| Old screen inside a system | StyleSeed | ss-audit or ss-build |
| Component inside a system | StyleSeed | ss-component |
| Standalone component | Hallmark | component scope |

## Hard gates

1. No interface ships with an open `serious` or `critical` accessibility finding. That is a threshold, not advice.
2. `sloplint --render --tier floor` must have zero FAIL before handoff.
3. Performance numbers are only reported when a runnable page exists. Otherwise they stay hypotheses and are labelled as such.
4. Facts are never invented. Missing numbers, quotes, logos, or testimonials simply do not exist.

## Install

Any Agent Skills host, one command:

```
npx skills add 0xshalah/tessera        # detects your agent, 75+ hosts
gh skill install 0xshalah/tessera      # GitHub CLI lane
```

No agent detection, or you prefer to control the path:

```
git clone https://github.com/0xshalah/tessera.git
cd tessera
./install.sh                       # detect installed harnesses
./install.sh --harness auto        # every harness found on this machine
./install.sh --harness claude-code,cursor
./install.sh --harness all         # every known host directory
./install.sh --project             # repo scope, uses .agents/skills
./install.sh --list                # show the path table
```

Hosts without a skills system get a generated pointer (`AGENTS.md`, `GEMINI.md`, `.cursor/rules`, `.clinerules`, `.windsurf/rules`, Copilot instructions). Regenerate with `node scripts/build-adapters.mjs`, check with `--check`. Details and per-host evidence: docs/harness-matrix.md.

### Dependencies

Tessera is a router, so the skills it routes to must exist:

- `hallmark` (required for new pages)
- `styleseed` (required for system work)
- `unslop` (required for repairs, CC BY 4.0, credit Damir Sokolovsky)
- `extract-design-system` (optional, system extraction from a legacy site)
- `a11y-agents` (required gate, vendored, not installed as skills)
- `web-quality-skills` (optional performance budgets)

Vendored scanners default to `~/.hermes/vendor/design/`. On another host, put them anywhere and point `TESSERA_VENDOR_ROOT` at the folder. Do not register their 113 sub skills individually.

## Verify after install

```
python3 <skill-dir>/scripts/validate-skill.py <skill-dir>/SKILL.md
```

`<skill-dir>` is wherever your host installed it, for example `~/.claude/skills/tessera`, `~/.agents/skills/tessera`, `~/.cursor/skills/tessera`, or `~/.hermes/skills/creative/tessera`. To confirm the host sees it, ask that host to list skills (`hermes skills list`, `/skills list` in Gemini CLI, the Skills panel in Cursor).

The validator checks the Agent Skills spec fields, version, required sections, and the no em dash rule. It is the same script CI runs.

## Layout

```
SKILL.md                  the router itself
AGENTS.md                 generated pointer for AGENTS.md readers
CLAUDE.md                 generated one line import
GEMINI.md                 generated pointer
.cursor/rules/            generated glob scoped rule
.clinerules/              generated path scoped rule
.windsurf/rules/          generated model decision rule
.github/copilot-instructions.md  generated pointer
.codex-plugin/            Codex plugin metadata
.claude-plugin/           Claude Code plugin and marketplace
docs/harness-matrix.md    per host paths and evidence
install.sh                install into one or many harnesses
scripts/build-adapters.mjs generates every pointer, --check detects drift
scripts/validate-skill.py frontmatter and structure check
references/routing.md     expanded routing table and tie breakers
references/gates.md       what each gate runs and how to waive
.github/workflows/ci.yml  validate on push and pull request
.github/workflows/release.yml  package a zip on tag
```

## License

Tessera's own text is licensed CC BY-NC-SA 4.0: attribution, non commercial, share alike. If you remix it, credit it and keep the same license.

The skills Tessera routes to keep their own licenses and are not bundled here. See ACKNOWLEDGEMENTS.md. unslop in particular is CC BY 4.0 by Damir Sokolovsky and its credit must travel in any copy or adaptation.

Commercial use is not granted by this license. If you need it, ask the author.
