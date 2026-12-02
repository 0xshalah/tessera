# Gates

Every gate here is a command with a pass condition. If a gate cannot run, say so in the report. Never report a gate as passed when it was skipped.

## 1. sloplint

Referee for both pipelines. unslop has no linter of its own, so this is the neutral judge.

```
node <hallmark>/scripts/sloplint.mjs <file> --render --tier floor
```

- Pass condition: zero FAIL lines.
- REFLEX findings may be waived, but the report must state each waiver and the reason.
- Without `--render`, the render tier checks are absent. Say that the render tier was skipped, do not count it as passing.

## 2. Accessibility

Hard gate. Holds for both new pages and repaired screens.

```
INPUT_SCAN_TYPE=web INPUT_PROFILE=strict INPUT_FAIL_ON=serious \
  node ~/.hermes/vendor/design/a11y-agents/action/scan.mjs
```

- Pass condition: zero `serious` and zero `critical` findings.
- `moderate` and `minor` may ship, but must be listed in the handoff.
- Specialists, called only when the scan points at them:
  - `contrast-master` for color pairs near the threshold
  - `keyboard-navigator` for focus order and traps
  - `playwright-scanner` for dynamic states the static scan cannot reach
- Do not copy the 113 vendored skills into the skills directory. Call them from the vendor path.

## 3. Performance

Optional and conditional. Only meaningful when a runnable page exists.

```
read ~/.hermes/vendor/design/web-quality-skills/skills/core-web-vitals/SKILL.md
```

- Pass condition depends on the project budget. When no budget is stated, use LCP under 2.5s, CLS under 0.1, INP under 200ms on a mid range mobile profile.
- Without a runnable page, the numbers are hypotheses. Label them as such or omit them.

## 4. StyleSeed applied checks

Only when a system exists and a browser harness is available.

- Run the applied checks workflow from `styleseed/workflows/`.
- Without a harness, run the manual checklist and state that automatic checks were skipped. A manual checklist is not a substitute for the a11y gate.

## Waivers

A waiver needs three things: the finding, the reason it cannot be fixed now, and who accepted it. A waiver without an owner is a silent failure. Write waivers into the handoff, not into a comment nobody reads.

## Gate order

Run sloplint first, then accessibility, then performance. Cheap and deterministic checks come before expensive ones, so a failure early does not waste a browser run.
