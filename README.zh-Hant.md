# 香港法例形式化研究 🇭🇰
### Hong Kong Law in Lean

[English](README.md) · [閱讀研究報告](REPORT.md) · [離線互動版](site/index.html#tc/findings) · [重現核查過程](docs/HKEL.md) · [查閱數據](results/)

**條號相差一個字母，會把讀者帶到哪裏？**

《領養條例》第 28(1)(b) 條英文引 **27A(3)**，中文引 **27(3)**。兩種文本的第 27 條均只有兩款。第 27A(3) 條則涉及指定獲認可機構。可先[核對兩個文本及修訂沿革](docs/PAIRED.md)，再判斷是否有需要跟進。

《九廣鐵路公司條例》也有一個按現行編號找不到的提述。翻查舊法，便可找到有關鐵路現代化及電氣化計劃。這次應保留舊條文的線索。[兩個例子的處理方法不同。](docs/STALE.md)

本專案把電子版香港法例的英文及繁體中文 XML 轉成 Lean 4 資料，核對條文層級及交叉提述，並用個別法律規則測試不同事實和解釋會如何改變結果。

## 2026 年 12 月核查結果

| 核查範圍 | 數量 | 證據 |
| --- | ---: | --- |
| 兩份清單共有的章號及文件編號 | **3,174** | [法例目錄及狀況](docs/CATALOGUE.md) |
| 已由 Lean 重組並核對的 XML 檔案 | **6,348 / 6,348** | [逐份檔案紀錄](data/editions_20261207.tsv) |
| 逐檔比對 SHA-256 的原文位元組 | **521,542,271** | [執行紀錄](results/release.json) |
| 由 Lean 程式核對層級及狀態的結構項目 | **1,134,167** | [條文結構](docs/PROVISIONS.md) |
| 掃描的 XML 提述標記 | **659,426** | [引用作用](docs/ROLE-SCAN.md) |
| 中英文配對、按同章編號查找的提述 | **22,639 組** | [查找規則](docs/ADDRESSES.md) |

律政司的[兩份一覽表](https://data.gov.hk/tc-data/dataset/hk-doj-hkel-list-of-legislation-current)於 **2026 年 12 月 7 日**產生。八個[現行版本壓縮檔](https://data.gov.hk/tc-data/dataset/hk-doj-hkel-legislation-current)均已下載及核對。「現行版本」清單也收錄已廢除或暫停實施的紀錄。兩種語文各有檔案，亦不保證兩份均有實質正文。

> **是否已全部轉成 Lean？** 清單內每份 XML 都已轉成 Lean 資料，並由 Lean 重組後核對。儲存庫提供索引、結構資料、證明和全文生成工具。完整原文及生成的全文檔案留在本機。法律規則方面，部分條文已另行建立可執行模型。遇到個案，仍須查閱適用版本、判例及事實。

## 有哪些值得跟進的地方？

| 發現 | 覆核重點 |
| --- | --- |
| [3 個 XML 連結](docs/LINKS.md) · 第 112、117、594B 章 | 顯示文字與實際連結可能指向不同章號。建議只核對相應連結，保留文字。 |
| [3 處中英文引文差異](docs/PAIRED.md) · 第 290、622、375 章 | 一處相差字母 A，一處指向不同的公司紀錄，另一處涉及括號及條文層級。 |
| [400 組查無相同 XML 識別碼的提述](results/missing-review.tsv) | 197 組可依印刷編號在兩種文本找到。其餘須核對修訂對象、其他法例、沿革、排版及附表。[其中五組宜直接覆核。](docs/STALE.md) |
| [5,812 次配對罰款級數](docs/FINES.md) | 在 778 章核對同一法定對照表。須分清訂明罰則和授權訂立規例兩種情況。 |
| [60 組狀態須查明的提述](docs/INACTIVE.md) | 兩組指向已標明廢除的條文，值得優先追查。其他多涉及分階段實施或保留條文等情況。 |
| [225 組互相連通的釋義](docs/DEFINITION-SCAN.md) | 例如「骨灰」與「人類遺骸」互相提述，但其中一個定義明文排除另一個。兩者可以並存。 |

各項核查範圍不同，亦有重疊，不宜加總成「法例錯誤數目」。[研究報告](REPORT.md)列出原始觀察、可能解釋和建議處理方法。另有[四宗香港已制定的修訂實例](docs/CORRECTIONS.md)，可比較修訂前後的差別。

## 在本機試用

下載儲存庫後，直接開啟 [site/index.html](site/index.html#tc/findings)，切換至繁體中文。毋須架設伺服器或安裝套件。在 GitHub 點選 HTML 連結只會看到原始碼。互動版可按章號或中英文名稱查找法例、對照提述，亦可改動例子的日期和事實。

完整核對需要支援 XML 的 **Python 3.10 或以上版本**、**Lean 4.36.0** 及 **Node.js 22 或以上版本**。在專案根目錄執行以下命令。

```sh
scripts/check.sh --offline    # 核對已保存的資料，執行 Python 及 JavaScript 測試
scripts/bootstrap-lean.sh     # 如已有指定版本的 Lean 和 Lake，可略過
scripts/check.sh              # 另編譯 Lean，核對條文結構及 17 組跨程式結果
```

要查閱個別條文的版本及位置，可用 `python3 scripts/lookup.py 622 s619_6_b`。加上 `--lean` 便可生成核對兩個版本狀態路徑的證明。[查找示例](docs/PROVISIONS.md)另列識別碼重複的情況。

只需核對 Lean 函式庫及證明時，可用 `scripts/check.sh --proofs`。安裝工具會核對官方壓縮檔的 SHA-256，並把 Lean 裝在 `.cache/lean`。解壓需要 `zstd` 或支援該格式的 `tar`。

### 生成兩種語文的全文 Lean 檔案

macOS 可執行 [Run-HKLaw.command](Run-HKLaw.command)。也可在終端機選擇下列其中一行。

```sh
scripts/current.sh --roundtrip                    # 下載最新清單，核對並重組全文
scripts/current.sh --from DIRECTORY --roundtrip   # 重用已存放在同一資料夾的十個原檔
```

本次八個壓縮檔合共約 **1.93 GB**，請另預留數 GB 給編譯器及輸出。以 Apple 晶片 Mac 重跑，原檔及編譯器已備妥，部分函式庫亦已編譯，6,348 份全文全部重新核對，需時約 **5 分 13 秒**。不同電腦的時間會有差異。`.cache/hkel/all/<release>/complete/manifest.json` 把章號和語言對應到全文檔案。`verification.json` 記錄核對結果。官方資料按星期更新，新一次結果可能不同。[下載指引](docs/DOWNLOADS.md) · [核對及重現](docs/HKEL.md)。

## 法律原因引用與法律後果引用，能否分辨？

**可以把兩種解釋分開建模，並檢查在甚麼事實下得出不同結果。** 例如《僱傭條例》第 39(2A) 條把另一款的安排適用於新情況，可測試 47 和 48 小時通知的差別。第 8A(1) 條則用假設情況下須付的款額作計算基礎。兩個德文名稱（Rechtsgrundverweisung、Rechtsfolgenverweisung）在此用作分析工具。要判斷香港條文實際引入哪些條件、後果、程序或定義，仍須細讀上下文。[作用線索](docs/ROLE-SCAN.md) · [四個例子](docs/REFERENCES.md)。

| 其他研究 | 內容 |
| --- | --- |
| 憲制文件 | [《基本法》160 條](docs/SOURCES.md) · [立法會表決](docs/ANNEX.md) · [時間線](data/timeline.json) |
| 公司法 | [備存及查閱紀錄](docs/RECORDS.md) · [舊條號及保留條文](docs/CONTINUITY.md) · [2014 年存檔](docs/COMPANIES.md) |
| 僱傭 | [工時](docs/EMPLOYMENT.md) · [最低工資](docs/WAGES.md) · [釋義與事實](docs/DEFINITIONS.md) |
| 法例沿革 | [重新編排或取代](docs/REARRANGED.md) · [印刷編號與 XML 識別碼](docs/ALIGNMENT.md) |

如有補充，請附章號、具體條文、語言、版本、相關日期及來源，並說明哪些事實會令結論改變。[覆核清單](docs/REVIEW.md) · [法源及日期說明](docs/SOURCES.md)。

研究構思參考 [madeyexz/taiwan-law-lean](https://github.com/madeyexz/taiwan-law-lean)。本專案只研究香港的法律及制度。

資料由律政司經[政府資料一線通](https://data.gov.hk/tc/terms-and-conditions)提供。香港特別行政區政府及相關機構保留有關資料的知識產權。《基本法》資料來自政制及內地事務局。本專案屬獨立研究，不提供法律意見或官方核證。
