# Hong Kong Law in Lean 4 · 香港法例形式化研究

[繁體中文](README.zh-Hant.md) · [Findings](REPORT.md) · [Contribute](JOIN.md) · [Documentation](docs/README.md)

Compare bilingual legislation, trace citations across amendments and test legal readings against explicit facts.

## Contribute one task with your agent

Paste this line into Codex or Claude Code.

```text
Help me contribute to Hong Kong Law in Lean by following https://raw.githubusercontent.com/reowszer/hong-kong-law-lean/main/join.txt
```

[Local and offline setup](JOIN.md) · [Agent instructions](join.txt) · [Review process](CONTRIBUTING.md) · [Style](STYLE.md)

Pick a provision on [the offline board](site/contribute.html#en). Return one rule, counterexample or question as JSON. No account, AI or Lean installation required. The board indexes all IDs and includes eight reading copies. For other texts, submit a source question or [build the full kit](docs/COMMUNITY.md#reproduce-the-kit).

**Legal modelling is partial.** Lean checked all 6,348 XML editions in the 7 December 2026 Hong Kong e-Legislation snapshot. Each proof applies to a specific reading and its assumptions.

Read the applicable text alongside [relevant judgments](docs/REVIEW.md#case-law). Cite the paragraph supporting a reading and test alternatives against the same facts. The [Cap. 59 example](contribute/entries/laterProduction.json) treats the reasonableness of the place and the time limit as separate inputs. A missing decisive fact gives `unknown`.

## Try a rule

Open `site/rules.html` locally in a browser. Select Basic Law Article 75 and set total membership to 90. Attendance of 45 meets the minimum, 44 falls short. Clear total membership to get `unknown`.

With Lean 4.36.0 installed, run the same [quorum test](docs/RULEBOOK.md) from the repository root.

```sh
lake build hkrules
.lake/build/bin/hkrules BL 75 quorum allMembers=90 membersPresent=45
```

## Findings to review

| Observation | Follow-up |
| --- | --- |
| [Cap. 290 s. 28(1)(b)](docs/PAIRED.md) cites 27A(3) in English and 27(3) in Chinese. Section 27 ends at (2). | Check the enactment and both authentic texts. |
| [Cap. 372 s. 24](docs/STALE.md) refers to a paragraph absent from the current section. | The earlier text identifies the railway scheme. Preserve that history. |
| [Five XML links at four locations](docs/AUTHORITY.md) point to unexpected targets. | Test the link separately from the displayed law. |
| [Basic Law Article 158](docs/CHARTER-ECONOMY.md#article-158) protects prior judgments. | Vary who is covered by an order under the reading in *Ng Siu Tung*. [Review case authority](docs/REVIEW.md#case-law). |

[Explore citations offline](site/index.html) · [Read the report](REPORT.md) · [Check the sources](docs/SOURCES.md)

## Coverage

| Unit | Verified or modelled |
| --- | ---: |
| [Chapter and instrument IDs](docs/CATALOGUE.md), including historical entries | 3,174 |
| [XML files reconstructed by Lean](results/release.json) and compared by SHA-256 | 6,348 / 6,348 |
| [Structural entries checked](docs/PROVISIONS.md) | 1,134,167 |
| [Basic Law readings](docs/RULEBOOK.md) | 512 across 160 articles, plus 133 for annexes |
| [Paired main sections with a general reader entry](docs/COVERAGE.md) | 112 / 48,550 |
| [Interactive readings](results/rules-by-section.tsv) across all collections | 1,078 |
| [Synthetic cases](docs/RULEBOOK.md) agreeing in Lean and JavaScript | 12,896 |

A reading covers one proposition. [Specialist studies](docs/README.md) cover additional questions. Case-law review is selective.

## Reproduce

Use Python 3.10+ with XML support, Node.js 22+ and Lean 4.36.0. No pip or npm packages are required.

```sh
scripts/check.sh --offline  # saved data, Python and JavaScript
scripts/check.sh            # also build Lean and compare outputs
```

For a new download, run `scripts/current.sh --roundtrip` or [Run-HKLaw.command](Run-HKLaw.command) on macOS. Allow several GB. The [reproduction guide](docs/HKEL.md) covers toolchain setup, pinned archives and full XML regeneration. Live links can change.

## Sources

[Hong Kong e-Legislation](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current) from the Department of Justice via DATA.GOV.HK. The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data. [Terms](https://data.gov.hk/en/terms-and-conditions). Basic Law materials from the Constitutional and Mainland Affairs Bureau. Independent research. No official endorsement or legal advice.
