# 參與香港法例研究 · Contribute one example

交一項規則、反例或疑問。只需一個 JSON 檔，毋須帳戶、AI 或 Lean。

Return one rule, counterexample or question as a JSON file. You can work offline without an account, AI or Lean.

## 瀏覽器 · Browser

1. 在 GitHub 選 **Code → Download ZIP**，解壓後用新版瀏覽器開啟 `site/contribute.html`。收到研究包則開啟 `START.html`。選入門題或搜尋條文。
   On GitHub choose **Code → Download ZIP**. Extract it and open `site/contribute.html` locally in a modern browser. For a standalone kit open `START.html`. Pick a starter or search by title or chapter.
2. 選「自行填寫」，或複製提示詞給 AI，再貼回答案。如已轉題，按「開啟回覆所屬的題目」。
   Choose **No AI** or copy the prompt into a chat and paste the reply back. Use **Open the matching task** if needed.
3. 關頁或重新載入前下載 JSON，核對檔名和內容，交給分享者，或把檔案放入 `contribute/submissions/` 提出 pull request。
   Download and inspect the JSON before closing or reloading. Return it to the organiser or open a pull request with the file in `contribute/submissions/`. Browser checks cover format and available text. Nothing uploads automatically.

如引用判例，寫明法院、引註、段落和判案理由。合理性等判斷須另列，欠缺關鍵證據時保留「未知」。

If relying on a judgment, cite the court, case, paragraph and holding. State assessments such as reasonableness separately. Leave missing evidence unknown.

**私隱 · Privacy**　只用虛構例子。分享題號或提示詞，切勿複製本機網址。Use synthetic facts. Share a task ID or prompt. Exclude private facts, local paths and contact details.

## 代理 · Coding agent

用 Codex 或 Claude Code 開啟已下載的專案或解壓後的研究包，貼上其中一行。Open the downloaded repository or extracted kit in Codex or Claude Code and paste either line.

```text
Follow join.txt, STYLE.md and contribute/AGENTS.md in this repo. Pick one Hong Kong law task, check both official texts, run the local checks, and return one JSON proposal with the results.
```

```text
依照本專案的 join.txt、STYLE.md 和 contribute/AGENTS.md，選一項香港法例工作，核對中英官方文本，執行本機檢查，交回一份 JSON 建議及檢查結果。
```

[詳細雙語提示詞 · Detailed bilingual prompts](join.txt)

[格式及指令 · Format](contribute/AGENTS.md) · [風格 · Style](STYLE.md) · [選用技能 · Optional skill](skills/hk-law-contribute/SKILL.md)

## 本機核對 · Local checks

Use Python 3.10+ from the extracted folder. The first command checks [a worked example](contribute/entries/statement.json). Expect both quotes to match and nine tests to pass. The second creates a new draft.

```sh
python3 contribute/work.py check contribute/entries/statement.json --strict-source
python3 contribute/work.py start --any
```

Edit the draft at the path printed by `start`. Replace `FILE` with that path in `python3 contribute/work.py pack FILE --strict-source`. Add `--lean` for a rule if the Lean version in `lean-toolchain` is installed. If the local source is missing, pack a question without `--strict-source` and say which source was unavailable. Return the JSON from `contribute/outbox/` with the checks you ran and any limitations.

第一行核對中英引文和九個測試。第二行建立草稿並顯示路徑。填妥後，用草稿路徑取代 `FILE`，再執行 `pack`。有 `lean-toolchain` 指定的 Lean 版本時，可為規則加上 `--lean`。如缺少本機原文，交查證問題時省略 `--strict-source`，並註明欠缺哪份文本。交回 `contribute/outbox/` 內的 JSON，列出已做的檢查和限制。不同研究包可選到同一題。

## 法源 · Sources

Both editions of the kit index **3,174 IDs** from 7 December 2026. The compact kit includes eight reading copies. The full kit includes all IDs, some with historical or single-language content. If a source is missing, submit a question and mark it unverified. Check [HKeL](https://www.elegislation.gov.hk/), dates, savings, exceptions and relevant judgments. [Cap. 1 s. 10B](https://www.elegislation.gov.hk/hk/cap1/s10B) and the [Basic Law text decision](https://www.basiclaw.gov.hk/filemanager/content/en/files/basiclawtext/basiclawtext_doc12.pdf) have different scopes.

精簡版附八組文本，完整版涵蓋全部編號。缺原文時請提交待查問題。核對適用版本、生效日期、保留條文、例外及判例。通過測試仍須法律覆核。

Source data © The Government of the Hong Kong Special Administrative Region and relevant organisations. Department of Justice, Hong Kong e-Legislation, via [DATA.GOV.HK](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current). Rights retained. [Terms](https://data.gov.hk/en/terms-and-conditions). Reading copies use adjusted spacing and added search keys. Independent research, without official verification, endorsement or legal advice.
