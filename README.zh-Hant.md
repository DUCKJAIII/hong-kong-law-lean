# 香港法例形式化研究 · Hong Kong Law in Lean 4

[English](README.md) · [研究報告](REPORT.md) · [參與研究](JOIN.md) · [文件索引](docs/README.md)

對照香港法例中英文本，追查修例後的交叉提述，用 Lean 4 測試不同事實和法律解讀如何改變結果。

## 用 AI 代理完成一項工作

把這一行貼到 Codex 或 Claude Code。

```text
請按這份指引，和我一起參與香港法例 Lean 研究。https://raw.githubusercontent.com/reowszer/hong-kong-law-lean/main/join.txt
```

[本機及離線入門](JOIN.md) · [代理指引](join.txt) · [覆核流程](CONTRIBUTING.md) · [寫作及程式碼指引](STYLE.md)

在[離線選題頁](site/contribute.html#tc)選一條法例，提出規則、反例或疑問，交回一個 JSON 檔。毋須帳戶、AI 或 Lean。精簡版可搜尋全部編號，內附八組閱讀文本。其他條文可先交查證問題，或[建立完整研究包](docs/COMMUNITY.md#reproduce-the-kit)。

**法律規則只完成部分形式化。** 2026 年 12 月 7 日電子版香港法例清單所列的 6,348 份 XML 已全部由 Lean 重組並逐份比對。每項證明均以指定讀法及假設為限。

我們對照適用條文和[相關判例](docs/REVIEW.md#case-law)，列明判案理由及段落，再用同一組事實測試不同讀法。例如[第 59 章的示例](contribute/entries/laterProduction.json)分開處理地點和限期是否合理。欠缺關鍵資料時，結果保留為「未知」。

## 試算一條規則

用瀏覽器在本機開啟 `site/rules.html`，選《基本法》第 75 條。假設立法會全體議員有 90 人，45 人出席達到開會法定人數下限，44 人則不足。刪去全體人數，結果變為「未知」。

已安裝 Lean 4.36.0 的讀者可在專案根目錄執行[同一測試](docs/RULEBOOK.md)。

```sh
lake build hkrules
.lake/build/bin/hkrules BL 75 quorum allMembers=90 membersPresent=45
```

## 值得覆核的例子

| 觀察 | 下一步 |
| --- | --- |
| [《領養條例》第 28(1)(b) 條](docs/PAIRED.md)英文引 27A(3)，中文引 27(3)。第 27 條只有兩款。 | 對照制定文本和兩種真確文本。 |
| [《九廣鐵路公司條例》第 24 條](docs/STALE.md)提述的段落已不在現行條文。 | 舊版仍可識別有關鐵路計劃，應保留歷史線索。 |
| [4 個位置的 5 個 XML 連結](docs/AUTHORITY.md)指向非預期目標。 | 分開核對連結和畫面所見的條文。 |
| [《基本法》第 158 條](docs/CHARTER-ECONOMY.md#article-158)涉及先前判決的效力。 | 按《吳小彤》案測試判令涵蓋哪些人，另查[先例的約束力](docs/REVIEW.md#case-law)。 |

[離線查閱提述](site/index.html#tc/findings) · [完整報告](REPORT.md) · [法源](docs/SOURCES.md)

## 涵蓋範圍

| 單位 | 數量 |
| --- | ---: |
| [章號及文書編號](docs/CATALOGUE.md)，包括歷史紀錄 | 3,174 |
| [Lean 重組並以 SHA-256 核對的 XML](results/release.json) | 6,348 / 6,348 |
| [已核對的結構項目](docs/PROVISIONS.md) | 1,134,167 |
| [《基本法》讀法](docs/RULEBOOK.md) | 正文 160 條共 512 項，附件另有 133 項 |
| [通用試算頁收錄的中英配對正文條文](docs/COVERAGE.md) | 112 / 48,550 |
| [各組互動讀法合計](results/rules-by-section.tsv) | 1,078 |
| [Lean 和 JavaScript 結果一致的模擬情境](docs/RULEBOOK.md) | 12,896 |

每項讀法只處理一個命題，同條其他內容仍可補充。[專題研究](docs/README.md)另有模型。判例按研究問題選取。

## 重現結果

使用支援 XML 的 Python 3.10 或以上、Node.js 22 或以上及 Lean 4.36.0。毋須另裝 pip 或 npm 套件。

```sh
scripts/check.sh --offline  # 核對內附資料及執行 Python、JavaScript 測試
scripts/check.sh            # 另編譯 Lean 及比對結果
```

如要重新下載，執行 `scripts/current.sh --roundtrip`，或在 macOS 開啟 [Run-HKLaw.command](Run-HKLaw.command)。請預留數 GB 空間。[重現指南](docs/HKEL.md)列出工具、指定版本及生成全文的方法。網上版本可能更新。

## 資料來源

[電子版香港法例](https://data.gov.hk/en-data/dataset/hk-doj-hkel-legislation-current)由律政司經「資料一線通」提供。香港特別行政區政府及相關機構保留資料的知識產權。[使用條款](https://data.gov.hk/en/terms-and-conditions)。《基本法》資料來自政制及內地事務局。獨立研究，未經官方認可，不構成法律意見。
