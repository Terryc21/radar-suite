# Radar Suite (retired)

![Stars](https://img.shields.io/github/stars/Terryc21/radar-suite?style=flat) ![License](https://img.shields.io/github/license/Terryc21/radar-suite)

**This repository is retired and archived (December 2026).** The two skills that were still
maintained now live in their own repos, under shorter names:

| Was | Now | Command | Repo |
|---|---|---|---|
| `time-bomb-radar` | **time-bomb** | `/time-bomb` | [Terryc21/time-bomb](https://github.com/Terryc21/time-bomb) |
| `ui-enhancer-radar` | **ui-enhancer** | `/ui-enhancer` | [Terryc21/ui-enhancer](https://github.com/Terryc21/ui-enhancer) |

**time-bomb** finds Swift code that passes every test and crashes weeks later on aged data.
**ui-enhancer** reviews one SwiftUI view at a time, from a screenshot and the code behind it.

## Switching

In Claude Code, one command at a time:

```
/plugin uninstall radar-suite
```

```
/plugin marketplace add Terryc21/time-bomb
```

```
/plugin install time-bomb@time-bomb
```

```
/plugin marketplace add Terryc21/ui-enhancer
```

```
/plugin install ui-enhancer@ui-enhancer
```

Both skills read and write the same files in your project as before (`.radar-suite/` and
`.agents/ui-enhancer-radar/`), so your ledger, handoffs and color profiles carry over.

## What happened to the other skills

In November 2026 the suite was narrowed. Five skills were retired:

- **capstone-radar:** its A-F grades could read A on a scan that collected no evidence, and on the
  codebase it was built for it recommended SHIP while bugs were shipping past it. There is no
  replacement grader; to find bugs, use [bug-prospector](https://github.com/Terryc21/bug-prospector).
- **data-model-radar** and **roundtrip-radar:** their field-coverage check and CloudKit sharing
  guide moved into bug-prospector.
- **ui-path-radar:** [workflow-audit](https://github.com/Terryc21/workflow-audit) covers the same
  ground.
- **the radar-suite router:** with two skills left, there is nothing to route.

Their code is still in this repo's history and in the
[v2.1.2 release](https://github.com/Terryc21/radar-suite/releases/tag/v2.1.2).

## What is left here

Frozen copies of `time-bomb-radar` and `ui-enhancer-radar`, and the axis classification framework
they use, so existing installs keep working. They get no fixes. The full history of the suite is
in the [CHANGELOG](CHANGELOG.md).

## Related skills

- [**time-bomb**](https://github.com/Terryc21/time-bomb): Swift code that crashes on aged data
- [**ui-enhancer**](https://github.com/Terryc21/ui-enhancer): screen-by-screen SwiftUI review
- [**bug-prospector**](https://github.com/Terryc21/bug-prospector): hunt for bugs before a release
- [**bug-echo**](https://github.com/Terryc21/bug-echo): find the same bug elsewhere after a fix
- [**workflow-audit**](https://github.com/Terryc21/workflow-audit): trace SwiftUI user flows
- [**unforget**](https://github.com/Terryc21/unforget): a one-file list of deferred work

## License

Apache 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

## Author

Terry Nyberg, [Coffee & Code LLC](https://stuffolio.app/).
