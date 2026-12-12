# `skills`

[![CI][ci-shield]][ci-url]

> installable workflows for Claude Code

Use the Codex CLI from Claude Code for implementation, review and validation.

[ci-shield]: https://img.shields.io/github/actions/workflow/status/c3-oss/skills/ci.yml?label=ci&logo=github&style=flat-square
[ci-url]: https://github.com/c3-oss/skills/actions/workflows/ci.yml

## Install

Install with `npx skills`:

```bash
npx skills add c3-oss/skills                       # install all skills
npx skills add c3-oss/skills --skill codex-delegation
npx skills add c3-oss/skills --skill grok-delegation
```

Or add the Claude Code plugin marketplace:

```text
/plugin marketplace add c3-oss/skills
/plugin install c3-oss-skills@c3-oss
```

## Skills

| Skill | Description |
| --- | --- |
| `codex-delegation` | Delegate implementation, review, validation, and mass triage to GPT models through the Codex CLI. |
| `grok-delegation` | Delegate implementation, review, validation, and mass triage to Grok models through the Grok Build CLI. |

## License

Dedicated to the public domain under [CC0 1.0](LICENSE).

[![License][cc-shield]][cc-url]

[cc-shield]: .github/assets/cc-0.svg
[cc-url]: https://creativecommons.org/publicdomain/zero/1.0/
