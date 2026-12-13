# Style guide · 程式碼及文件風格

Use UTF-8, LF, a final newline and relative paths. Keep each change focused. Use synthetic facts. Exclude private cases, machine details, account names and credentials. Preserve Hong Kong terminology, exact quotations, dates and source credits.

採用 UTF-8、LF 及相對路徑。每次處理一個問題。沿用香港法定用語，保留引文、版本及出處。示例用虛構事實，刪去個人及本機資料。

## Code · 程式碼

| Area | Conventions |
| --- | --- |
| Lean 4 | Two spaces. `UpperCamelCase` types, `lowerCamelCase` definitions, `snake_case` theorems. State assumptions. Keep proof gaps, new axioms and native evaluation out of proofs. |
| Python | Four spaces. `snake_case` functions, `UPPER_CASE` constants, `pathlib.Path` paths. Use Python 3.10+ and the standard library in the kit. |
| Browser | Two spaces. Prefer `const` and `lowerCamelCase`. Pair English and Traditional Chinese labels. Render submissions with `textContent` or form values. |
| JSON | Name observable inputs. Keep the operative test out of `scope`. Model unknowns by omitting observations. See [format](contribute/AGENTS.md) and [examples](contribute/entries/). |

Test a trigger, near miss, missing fact and any exception. Edit generators or reviewed inputs, then regenerate. Keep drafts and downloads local.

測試成立、差一步才成立、資料不足及例外。不要把未知當成否定。修改產生程式或來源後，重新生成輸出。

## Documentation · 文件

- Lead with the result or next action. Use sentence case, short sentences and active verbs. Keep setup in guides, evidence in reports and field definitions in references.
- Cite the chapter, printed provision, version and source. Match both quotations to the same proposition. Label paraphrases. For a case, give the court, citation, paragraph and point relied on.
- Separate observation, assumption and proof. Give counts with denominators. Show one fact that changes the answer. Spell out any unresolved legal issue.
- Use fenced commands, relative links and an expected result. Report only checks run.

先寫結果或下一步。標明章號、條文、版本及出處。判例須列明法院、引註、段落及引用的法律原則。分開觀察、假設及證明。數字交代分母，指令附預期結果。

### Example · 示例

[Cap. 59 s. 6BA(7)(c)](contribute/sources.json), 28 April 2023. Assume the other conditions hold. If evidence of a like statement in the same register on the preceding day is missing, this model returns `unknown`.

第 59 章第 6BA(7)(c) 條，2023 年 4 月 28 日版本。假設其他條件成立，若未能查明緊接前一天是否在同一紀錄冊作出同樣聲明，結果為「未知」。

[Check the example](JOIN.md) · [Google developer documentation style](https://developers.google.com/style/highlights) · [Diátaxis](https://diataxis.fr/) · [Lean community style](https://mathlib.org/contribute/style.html)
