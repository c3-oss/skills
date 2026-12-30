# `skills`

[![CI][ci-shield]][ci-url]

> installable workflows for coding agents

Delegate work to the Codex CLI, and keep issues, pull requests and a project board in order.

[ci-shield]: https://img.shields.io/github/actions/workflow/status/c3-oss/skills/ci.yml?label=ci&logo=github&style=flat-square
[ci-url]: https://github.com/c3-oss/skills/actions/workflows/ci.yml

## Install

Install with `npx skills`:

```bash
npx skills add c3-oss/skills                       # install all skills
npx skills add c3-oss/skills --skill codex-delegation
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
| `project-board` | Keep issues, pull requests, labels and the cards of an organization board in order, with one format for all of them. |

`project-board` works in repositories that name their board. Its
[setup guide](skills/project-board/references/setup.md) covers the board and the
repository. The [C3 OSS board](https://github.com/orgs/c3-oss/projects/2) runs on it.

## License

Dedicated to the public domain under [CC0 1.0](LICENSE).

[![License][cc-shield]][cc-url]

[cc-shield]: .github/assets/cc-0.svg
[cc-url]: https://creativecommons.org/publicdomain/zero/1.0/
