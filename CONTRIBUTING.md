# Contribute · 參與研究

[Start](JOIN.md) · [Board](site/contribute.html) · [JSON format](contribute/AGENTS.md) · [Style](STYLE.md)

Choose one provision, fact or exception. Search [coverage](docs/COVERAGE.md), [existing readings](docs/RULEBOOK.md) and open changes first. Offline copies cannot reserve tasks. Different readings of one provision are welcome.

選一項規則、反例或疑問。先看現有讀法及待覆核建議。不同研究包可以選到同一題，請註明新讀法的分別。

## Submit · 交回

- **Without GitHub.** Return one checked JSON to the organiser. Include the pinpoint, any limitations and checks run. Omit personal data.
- **JSON proposal.** Place one file in [contribute/submissions/](contribute/submissions/) with its generated filename. Open a pull request and fill in the contributor sections of the [PR template](.github/pull_request_template.md). Leave the reviewer record for reviewers. Submit tooling changes separately.
- **Lean module.** For interacting rules, dates or quantifiers outside the JSON format, provide bilingual evidence, assumptions, a theorem and a counterexample. Update [imports](HKLaw.lean) and [proof checks](tests/Checks.lean). Run `scripts/check.sh`.

把 JSON 交給召集人，或保留程式產生的檔名，放入 `contribute/submissions/` 後開啟 PR。填寫 [PR 模板](.github/pull_request_template.md)內的投稿部分，覆核紀錄留給覆核者。複雜規則可另交 Lean 模組，工具改動請另開 PR。請勿附上私人資料。

## Review · 覆核

Record each pass, reviewer and date in the change discussion. Keep unresolved questions open.

| Pass | Required evidence |
| --- | --- |
| 1. Source · 法源 | Both texts where available, location, version, commencement, amendments, savings, cross-references and [case law](docs/REVIEW.md#case-law). |
| 2. Model · 模型 | Actor, effect, assumptions, exceptions, boundaries, missing evidence and reproducible Lean output for a rule. |
| 3. Independent challenge · 獨立覆核 | Strongest alternative, a fact distinguishing it, overlapping models and limits on public claims. |

逐項記錄覆核人、日期和結論。通過 Lean 只證明模型內的命題。法律解讀仍須覆核，每個獲接納的命題只按其範圍計算。

### When a snapshot or toolchain changes · 快照或工具版本更新時

Keep the original proposal, its release ID and the edition date. To reproduce its results, use the checker and sources for that release. To update the proposal for a newer release, start a fresh draft with the new checker. Locate the provision, recheck both texts and any changed conditions or exceptions, then rerun `check` and `pack`. Use the filename produced by `pack` and link the earlier proposal in the PR.

Use the [pinned toolchain](lean-toolchain) for the checkout under review. If the toolchain changes, rerun the relevant Lean checks and record the version used. Existing PR descriptions can keep their original headings.

保留舊投稿和當時的快照及版本日期。要重現舊結果，請用相應快照的原文及檢查器。若移至新快照，請用新檢查器建立草稿，重新定位條文、核對雙語文本及變更，再執行 `check` 和 `pack`。用新生成的檔名，並在 PR 連回舊投稿。工具版本更新後，按該版本的 `lean-toolchain` 重跑相關檢查並記錄版本。現有 PR 可保留原有小標題。

## Check the inbox · 核對投稿

Use a trusted checkout. Inspect the filename and text first. Copy only JSON. Never run code from a submission.

```sh
python3 contribute/work.py check contribute/entries/statement.json --strict-source --lean
python3 scripts/review_inbox.py --strict-source --lean
```

Only eight source pairs ship in the checkout. For others, [build the pinned library](docs/COMMUNITY.md) or check in the full kit. The inbox lists different readings together, flags identical JSON and reports errors per file. A nonzero exit needs investigation. Questions have no Lean proof.

收件匣會逐份列出錯誤及重複檔，保留同一條文的不同讀法。請使用可信版本核對。缺少文本時先查證法源。

Acceptance requires a separate reviewed change to a model or example and its generated results. Submissions never update coverage automatically.
