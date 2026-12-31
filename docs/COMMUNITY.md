# One clause at a time · 一次驗證一個命題

[Join](../JOIN.md) · [Contribution board](../site/contribute.html#en) · [中文選題](../site/contribute.html#tc) · [Data and examples](../results/community.json) · [Source coverage](../results/community-library.json)

## What the pilot demonstrates · 試點結果

| Unit | Count | Meaning |
| --- | ---: | --- |
| Chapter and instrument IDs | 3,174 | All records on the two dated HKeL lists, including records requiring status review |
| Basic Law articles | 160 | Individual selectors within A101. All already have preliminary readings |
| Paired main sections in the [restricted screen](COVERAGE.md) | 48,550 | 112 have general reader entries. The other 48,438 may overlap specialist work |
| Open starter questions | 15 | Suggestions about Cap. 59 s. 6BA. Contributors may choose any other passage |
| Worked JSON readings | 8 | Six from Cap. 59, one from Cap. 1014A and a repeat test of Basic Law Article 75 |
| Saved scenarios | 55 | Test cases for the eight readings. Each list is checked by a Lean theorem |

The examples form a separate training set. They do not add eight to any existing reader count. No measure of the percentage of legal meaning modelled follows from these figures. Every source requires a human judgment about its application. The [general theorem](../HKLaw/Community.lean) says that an engaged result requires established scope, a true condition and a false exception. Absence of evidence for an exception cannot by itself establish that the exception is false.

本批有 3,174 個章號及文書編號。這裏的 8 項示例和 55 個情境另行統計，不會加到原有通用讀法的數字。能找到條文、模型在給定條件下得出結果、法院如何解釋條文，三者須分開。未能確定適用範圍時，模型不會宣告條件已觸發。

## A day in the register · 昨天的紀錄冊

Read [Cap. 59 s. 6BA](https://www.elegislation.gov.hk/hk/cap59/s6BA), the [appointed day notice](https://www.elegislation.gov.hk/hk/cap59AH) and [the paired extracts](../contribute/sources.json). In this snapshot, Cap. 59 is the 28 April 2023 edition. Cap. 59AH is the 28 January 2021 edition. The notice shows 9 March 2001 in its heading and appoints **1 May 2001** for subsections (5), (7) and (8). The [LegCo paper](https://www.legco.gov.hk/yr00-01/english/hc/sub_leg/sc61/papers/b1133e01.pdf) discusses that date. Do not backdate the wording added by [the 2014 amendment, s. 41](https://www.legco.gov.hk/yr14-15/english/ord/ord022-2014-e.pdf#page=131) to 2001.

For this example, assume the applicable post-amendment text, the relevant undertaking and employed person, an issued unexpired relevant certificate and the appointed-day condition. Establish the relevant notice, course, certificate and actual dates separately. Model one demand at a time.

| Provision | Reading and one boundary |
| --- | --- |
| [6BA(7)(a)](../contribute/entries/carry.json) | The carry duty concerns time at work at the undertaking. The (1) definition recognises the document alternative for this purpose. |
| [6BA(7)(b)(i)](../contribute/entries/employerDemand.json) | A demand by the proprietor or a suitably authorised agent triggers the ordinary production branch, subject to (c). A request from an unauthorised person does not suffice. |
| [6BA(7)(b)(ii)](../contribute/entries/officerDemand.json) | An occupational safety officer's demand uses the separate route under (d). Do not assume the carrying alternative also satisfies production. |
| [6BA(7)(c)](../contribute/entries/statement.json) | On inability to comply with a (b)(i) demand, check for a like statement in that same register on the immediately preceding day. Missing records leave the answer open. |
| [6BA(7)(d)](../contribute/entries/laterProduction.json) | For the particular place and period following inability under (b)(ii), check that the demanding officer specified both and each is reasonable in all the circumstances. Rejection of a particular pair leaves other possibilities open. |
| [6BA(9)](../contribute/entries/applyAgain.json) | Check loss, defacement or destruction of an unexpired relevant certificate and the employment exception. Preserve the reasonably practicable timing qualification and distinguish the Commissioner's role under (10). |

例子以相關的修訂後版本及已核實的前提為限。第 (7)(a) 段的「攜帶」可以涉及獲處長認可的同等文件。第 (7)(b) 段則處理應要求出示證明書，須核對由誰提出要求，以及能否遵從。第 (c) 段提及在**同一紀錄冊**於**緊接前一天**作出的同樣聲明。找不到昨天的紀錄，並不等於已證實昨天沒有作出聲明。第 (d) 段另涉及提出要求的職業安全主任、地點和限期，以及在所有情況下是否合理。

The [Lean proofs](../HKLaw/Training.lean) characterise the carry, statement and later-production conditions for all observation sets in this model. They prove that the immediate and alternative branches for the same demand cannot both be engaged. They also test the document alternative for carrying. The selection of branches, the treatment of inability as a route to a different inquiry, the underlying statutory facts and the reasonableness assessment remain open to challenge. No issue of liability under subsections (12)–(16) is settled.

## Two other ways to contribute

- [Cap. 1014A](https://www.elegislation.gov.hk/hk/cap1014A) has both a main regulation 3 and an appendix rule 3. [The worked proposal](../contribute/entries/annualMeeting.json) concerns the occasion for the election. The notice rule in the appendix is a separate task. This is a test of the source boundary.
- [Basic Law Article 75](https://www.basiclaw.gov.hk/en/basiclaw/chapter4.html) already has an interactive model. [The numerical proposal](../contribute/entries/attendance.json) independently tests the half threshold, odd totals, impossible counts and unknowns. The model asks whether a lower bound is met. It does not settle the composition of the Council or the validity of a proceeding.

## Reproduce the kit

The checkout includes the compact catalogue and eight source pairs. To include all IDs, build the library from [the pinned archives](HKEL.md).

```sh
python3 scripts/community.py --check
python3 scripts/community.py --kit compact
node scripts/starter_prompt.cjs replace tc
node scripts/starter_prompt.cjs replace en
release_dir=.cache/hkel/all/a06088fd2679d2bf48262ac6
python3 scripts/contributor_sources.py --from "$release_dir" --check
python3 scripts/volunteer_library.py --from "$release_dir" --write
python3 scripts/volunteer_library.py --check --library .cache/contribute-library
python3 scripts/community.py --kit full
python3 scripts/verify_kit.py --lean
python3 scripts/share.py --write
python3 scripts/privacy_checks.py --project --share
```

`scripts/community.py --write` regenerates the compact page, example module and summary after an intentional change. Source identity uses SHA-256 over normalised uncompressed JSON with raw XML digests for both editions. Archive compression can vary by platform. The [kit test](../scripts/verify_kit.py) decodes the book blocks, checks all digests, extracts the allowlisted files into a clean directory, verifies a sample and rejects a deliberately altered expectation. Only use it for locally generated bundles.

For someone using only a chat application, [the starter exporter](../scripts/starter_prompt.cjs) prints a self-contained task in either language. Use any open ID from `python3 contribute/work.py list`. For other targets, open the full board and choose **Save prompt**. The corresponding recipient can return a JSON file without receiving the complete library.

### Local handoff and privacy · 本機交回與私隱

The [sharing step](../scripts/share.py) builds the **Share** folder locally from the tested kits. It refuses to replace edited handouts or unknown files. Use `python3 scripts/share.py --check` to compare the handouts to the current build. It does not publish them. Both ZIPs include [the style guide](../STYLE.md).

The [privacy check](../scripts/privacy_checks.py) examines proposed repository files, checksummed handouts, the ZIP allowlist, archive metadata, decompressed source blocks, and common identifiers such as account links, machine paths, email addresses and credential formats. The check excludes Git history and local operating-system attributes. Official source documents may refer to people and organisations. Review case details, filenames and prose manually before sharing.

The [inbox](../CONTRIBUTING.md) groups readings and flags duplicate files. Offline copies cannot reserve work. Download drafts before closing the tab.

兩個研究包均附有程式碼及文件風格指引。分享前請核對檔案清單及個人資料。程式會檢查常見格式，無法識別每個姓名或個案細節。官方資料可能載有姓名和機構名稱。檢查範圍不包括 Git 歷史及作業系統另加的檔案屬性。交回個別建議只需一個 JSON 檔案。

- `.cache/HKLaw-Join.html` works by itself in a browser with gzip decompression. No account or server is needed. The browser uses a chapter at a time. Chat prompts include at most 2,000 UTF-16 units per language of the target plus labelled starter references. The original passage remains visible when available.
- `.cache/HKLaw-Contribute.zip` contains the full board as `START.html`, the Python checker, Lean source, skill and guide. The CLI also reads the embedded source blocks. Keep the page with the other files.
- `.cache/HKLaw-Quickstart.zip` includes the same tools with eight source pairs. It can route work for other identifiers but cannot verify unavailable quotes.

## What source matching can miss

The reading copies give search coordinates for main bodies. XML keys can repeat, differ between languages, or differ from printed labels. The program distinguishes a unique section from a nested paragraph reusing the same ID, as in Cap. 228 s. 37. Other repeated occurrences receive suffixes such as `~1`. These are internal navigation aids. A matching key can still denote different subject matter. `doc` provides a fallback with a required human pinpoint.

In the 1 February 2018 edition of Cap. 139B, the English XML nests paragraphs (a) and (b) within reg. 4AA(1). The Chinese XML places both directly under reg. 4AA. For this layout, `keys` and `show` flag the shorter subsection span and point to the paired parent. Use `show 139B s4AA` to compare the passages. For a quotation from either paragraph, use anchor `s4AA` and give the precise printed pinpoint. [English](https://www.elegislation.gov.hk/hk/cap139B!en) · [中文](https://www.elegislation.gov.hk/hk/cap139B!zh-Hant-HK)

第 139B 章 2018 年 2 月 1 日版本的英文 XML 將第 (a) 及 (b) 段放在第 4AA(1) 條內，中文 XML 則將兩段直接放在第 4AA 條下。`keys` 及 `show` 會提示較短的款項範圍，並指向兩種文本共有的上層條文。可用 `show 139B s4AA` 對照兩種文本。引用這兩段時使用 `s4AA`，並填寫準確的印刷條號。

Basic Law selectors use numbered cells in the A101 XML. Comparing their body fingerprints with the separate chapter-page extraction flags 12 English and 13 Chinese article bodies for inspection in this snapshot. List markers, editorial notes and presentation can affect this comparison. [The lists](../results/community-library.json) are diagnostic, with no finding of a legal discrepancy.

An exact quote match checks a substring only. It cannot establish translation equivalence, completeness, legal force, commencement or context. Review original tables and notes and the [jurisdiction-specific source rules](SOURCES.md). The normalised files are research aids. [Data rights and attribution](../JOIN.md) travel with the kit.
