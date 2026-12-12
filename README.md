# Hong Kong Law in Lean 🇭🇰
### 香港法例形式化研究

[繁體中文](README.zh-Hant.md) · [Read the findings](REPORT.md) · [Explore offline](site/index.html) · [Reproduce the run](docs/HKEL.md) · [View the evidence](results/)

**What changes when a citation is off by one letter?**

The English text of the Adoption Ordinance points to **27A(3)**. The Chinese text points to **27(3)**. Section 27 ends at (2). Section 27A(3) contains the relevant designation provision. [Read both passages and the amendment history.](docs/PAIRED.md)

A different puzzle appears in the railway legislation. The referenced paragraph has disappeared from the current section, but the old text still identifies the scheme. Both lookups fail in much the same way. They call for [different responses](docs/STALE.md).

This project brings the English and Traditional Chinese editions of Hong Kong e-Legislation into Lean 4. It checks where references lead, compares the two texts and tests how a proposed legal reading behaves when facts change.

## The December 2026 run

| Checked | Result | Inspect |
| --- | ---: | --- |
| Chapter and instrument identifiers in both lists | **3,174** | [Catalogue](docs/CATALOGUE.md) |
| Full XML editions reconstructed by Lean | **6,348 / 6,348** | [Per-file checksums](data/editions_20261207.tsv) |
| Original XML bytes matched by SHA-256 | **521,542,271** | [Run record](results/release.json) |
| Structural entries checked by the Lean executable | **1,134,167** | [Hierarchy](docs/PROVISIONS.md) |
| XML reference elements inspected | **659,426** | [Role analysis](docs/ROLE-SCAN.md) |
| Paired, explicit same-file lookups | **22,639** | [Address checks](docs/ADDRESSES.md) |

The two [official lists](https://data.gov.hk/en-data/dataset/hk-doj-hkel-list-of-legislation-current) were generated on **7 December 2026**. The run covers all eight [current-version archives](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current). “Current version” includes entries recording a repeal or a suspension. A paired catalogue record may be a language placeholder.

> **What is in Lean?** Every listed XML file was converted to Lean data and reconstructed. The repository includes the typed edition index, structural evidence, proofs and the generator for full-text modules. The large text copies stay local. Executable legal models cover particular rules and assumptions. Courts, judgments, historical versions and individual facts still matter.

## Start with the evidence

| Finding | Why read it |
| --- | --- |
| [Three XML links](docs/LINKS.md) · Caps. 112, 117, 594B | A destination can be wrong even when the displayed words are right. Check the markup before considering a drafting change. |
| [Three bilingual passages](docs/PAIRED.md) · Caps. 290, 622, 375 | A missing A, two different record provisions and a pair of parentheses raise three distinct questions. |
| [400 unsuccessful lookups](results/missing-review.tsv) | Printed numbering recovered 197 in both languages. History, schedules, other instruments and layout explain why the remaining results need context. [Five groups merit closer inspection.](docs/STALE.md) |
| [5,812 paired fine levels](docs/FINES.md) | One statutory scale tested across 778 chapters. A power to prescribe a fine and an offence provision require different readings. |
| [60 target-status reviews](docs/INACTIVE.md) | Two references to repealed sections deserve priority research. Commencement and savings explain many other flags. |
| [225 groups of interlinked definitions](docs/DEFINITION-SCAN.md) | “Ashes” and “human remains” refer to one another because one definition contains an exclusion. Lean verifies the graph. Read the words before drawing a legal conclusion. |

These figures overlap. They do not give a count of legal defects. The [report](REPORT.md) separates machine observations, suggested changes, historical controls and open questions. The [corrections study](docs/CORRECTIONS.md) replays four amendments actually enacted in Hong Kong.

## Try it on a Mac or Linux

For the interactive reader, download the repository and open **[site/index.html](site/index.html)** locally. GitHub shows the HTML source. The reader works without a server or network connection. Select a finding, search for a law by title or chapter, or vary the facts in a worked example.

For the code, use **Python 3.10+ with XML support**, **Lean 4.36.0** and **Node.js 22+**. No pip or npm packages are needed. Run from the project root.

```sh
scripts/check.sh --offline    # saved data, Python and JavaScript checks
scripts/bootstrap-lean.sh     # optional if the pinned Lean and Lake are installed
scripts/check.sh              # also build Lean, check the hierarchy and compare 17 result groups
```

To locate the two editions behind a finding, try `python3 scripts/lookup.py 622 s619_6_b`. Add `--lean` to emit proofs for those two recorded status paths. The [lookup guide](docs/PROVISIONS.md) also demonstrates a duplicated key.

Use `scripts/check.sh --proofs` for the Lean library and proof examples without native linking or Node. The optional [bootstrap script](scripts/bootstrap-lean.sh) checks a platform-specific SHA-256 before extracting the official Lean release into `.cache/lean`. It needs `zstd` or compatible `tar`.

### Generate all full-text Lean files

On macOS, run [Run-HKLaw.command](Run-HKLaw.command). From a terminal use one of these alternatives.

```sh
scripts/current.sh --roundtrip                    # download and verify the latest edition lists
scripts/current.sh --from DIRECTORY --roundtrip   # reuse the ten files in a saved download
```

Allow several GB of free space. This release's ZIPs used **1.93 GB**. A full recheck on an Apple silicon Mac took **5 min 13 s** with the archives and compiler already installed, the library partly built and zero text checks reused. Timing varies by machine. The launcher prints the new report path. Under `.cache/hkel/all/<release>/complete/`, `manifest.json` maps each edition to a full Lean module and `verification.json` records exactly what passed. Weekly updates may change the release. [Download guide](docs/DOWNLOADS.md) · [Extraction and replay](docs/HKEL.md).

To replay the research tables for this exact release after the round trip, run `python3 scripts/replay.py .cache/hkel/all/a06088fd2679d2bf48262ac6`. The [reproduction guide](docs/HKEL.md) distinguishes this evidence check from a new weekly import.

## Test a reading

Does a reference carry the other provision’s **conditions** or only its **consequence**? In [Cap. 57](docs/REFERENCES.md), try moving alternative-holiday notice from 47 hours to 48. Then consider a payment measured by what would hypothetically have been payable. The [bilingual scan](docs/ROLE-SCAN.md) finds wording to examine. The legal model states its assumptions separately.

```lean
import HKLaw
open HKLaw

#eval Continuity.notice114 (some 20140302) none none none  -- preserveOld
#eval Continuity.notice114 (some 20140303) none none none  -- needsReview
#eval Annex.governmentPass ⟨40, 50, 20, 50⟩               -- true
#eval Annex.memberPass ⟨40, 50, 20, 50⟩                   -- false

#print axioms HKLaw.Current.Snapshot.totals
#print axioms HKLaw.Reading.differ_iff
```

| More examples | Explore |
| --- | --- |
| Constitutional material | [160 Basic Law articles](docs/SOURCES.md) · [Voting](docs/ANNEX.md) · [Timeline](data/timeline.json) |
| Company law | [Records and access](docs/RECORDS.md) · [Old section numbers](docs/CONTINUITY.md) · [2014 archive](docs/COMPANIES.md) |
| Employment | [Working hours](docs/EMPLOYMENT.md) · [Minimum wage](docs/WAGES.md) · [Definitions and facts](docs/DEFINITIONS.md) |
| Legislative history | [Rearranged or replaced chapters](docs/REARRANGED.md) · [Printed numbers and XML keys](docs/ALIGNMENT.md) |

## Reviewing a finding

Please include the chapter, provision, language, exact version, relevant date, authority and a fact that distinguishes the possible readings. [Review checklist](docs/REVIEW.md) · [Source notes](docs/SOURCES.md) · [Model boundaries](docs/WORKED-EXAMPLES.md).

The project idea was inspired by [madeyexz/taiwan-law-lean](https://github.com/madeyexz/taiwan-law-lean). The legal research and models here concern Hong Kong.

Hong Kong e-Legislation data comes from the Department of Justice via [DATA.GOV.HK](https://data.gov.hk/en/terms-and-conditions). The Government of the Hong Kong Special Administrative Region and relevant organisations retain intellectual property rights in the data. Basic Law materials are credited to the Constitutional and Mainland Affairs Bureau. This independent research provides no legal advice or official verification.
