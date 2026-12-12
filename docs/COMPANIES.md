# Following a predecessor Ordinance · 追查《前身條例》

[Project](../README.md) · [Archived data](../data/companies_2014.json) · [Extractor](../scripts/companies.py) · [Lean statements](../HKLaw/Companies.lean) · [Transition examples](CONTINUITY.md)

**A number can identify an earlier legal event.** A company may have been struck off under a provision that has since been repealed. When a later provision asks how the company was struck off, replacing that number with a modern counterpart can change the question.

**舊條號可能用來辨明過去發生的法律事件。** 例如，公司名稱可能是按其後遭廢除的條文從登記冊剔除。若新例要查明當年剔除的依據，把舊條號一律換成現行條號，便可能改變問題本身。

## The bilingual result

We read the [2014 edition of the Companies Ordinance, Cap. 622, WIPO Lex 15683](https://www.wipo.int/wipolex/en/legislation/details/15683). This is an archival reproduction of a Hong Kong enactment. For an actual matter, choose the relevant date and check the [verified text on HKeL](https://www.elegislation.gov.hk/hk/cap622). The population is the 921 numbered main sections in each language. The eleven schedules are outside this count.

| Measurement | English | 繁體中文 |
| --- | ---: | ---: |
| Main sections in source order | 921 | 921 |
| Sections containing a matched predecessor number | 47 | 47 |
| Matched number occurrences, including repetitions | 97 | 97 |
| Distinct source section and old section pairs | 69 | 69 |
| Different old section labels | 44 | 44 |
| Sections with the specific pre-amendment qualifier | 2 | 2 |
| Whole-section commencement remarks in this edition | 15 | 15 |
| Partial commencement remarks in this edition | 7 | 7 |

The two sorted lists of section labels agree **within each source section**, including repeated labels. A match at section level does not check subsection numbers, the exact date of the earlier text, how the two languages express a condition, or whether a provision remains in force. The archive includes sections with commencement remarks. No status is inferred from a missing remark.

中英文各有 47 條出現匹配，按條文分組後，兩個文本的舊條號及重複次數相同。這是條號層面的檢查。相同條號仍須核實款項、時間、適用範圍和法律效果。存檔內的實施附註只反映當年版本。

## Four cases worth opening

| Section in the [archive](https://www.wipo.int/wipolex/en/legislation/details/15683) | What the check found | Why it matters |
| --- | --- | --- |
| 369 | Two occurrences of old s.111 and one of s.122 | The accounting context expressly concerns provisions whose effect continues. Read [Schedule 11](https://www.cr.gov.hk/en/companies_ordinance/docs/schedule11-e.pdf) before proposing a replacement. |
| 453 and 454 | Old ss.153 and 153A, with pre-amendment qualifications | A label alone loses the relevant version. Each provision defines the version it uses. |
| 766(1)(a) | Old ss.291(6) and 291A(1) | The English qualifier follows both coordinated clauses. The Chinese text repeats it. Looking only for the nearest English number yielded one fewer hit. |
| 921 | No matched old section label | This section supplies a general continuity rule. It can control a reading even with no explicit old section number to follow. |

In s.766 the baseline English pattern produced 96 occurrences and 68 distinct pairs across the chapter. Manual inspection led to a **narrow additional pattern** for the shared qualifier. The extractor retains the extra hit under `shared_qualifier`. The resulting agreement is a regression check on this edition. It cannot estimate precision on unseen legislation. The [synthetic negative control](../tests/test_companies.py) changes the connecting words to make sure the parser does not extend this reading to arbitrary prose.

第 766(1)(a) 條是一次實際的程式漏讀。英文把《前身條例》這項限定放在兩個分句之後，中文則重複列出。初次比對只讀到英文的第 291A(1) 條。覆核後補上並列句式，兩種文本均讀到第 291(6) 及 291A(1) 條。這說明雙語核對可用來發現擷取器本身的問題。

### Which old provisions can still matter?

Start with the particular enactment. In this archive see s.2(2)(b) and its limits, s.914 on the reach of savings, and [ss.920–921](https://www.cr.gov.hk/en/companies_ordinance/docs/full-e.pdf#page=933) on continuity. Section 921 addresses references in both directions. Its application depends on the particular re-enactment, the context, the relevant time, circumstances and purpose, and specific transitional or saving provisions. A source and target having similar titles establishes none of those facts. See the [Registry’s destination table](https://www.cr.gov.hk/en/companies_ordinance/docs/reference-table_02-e.pdf#page=13) and the [worked cases](CONTINUITY.md).

## Reproduce the audit

Run from the project root. The first two commands only read the saved projection.

```sh
python3 scripts/companies.py
python3 scripts/companies.py --section 766
```

For a fresh comparison, use **one** of these input methods. The extraction used for this report was from the two rendered texts. The direct HTML download is provided for networks where WIPO supplies both complete texts. It can fail if a site responds with a shell, an access page or changed markup.

```sh
mkdir -p .cache
python3 scripts/companies.py --fetch --write .cache/companies.json
python3 scripts/companies.py --html .cache/wipo-15683.html --write .cache/companies.json
python3 scripts/companies.py --extract .cache/co-en.txt .cache/co-tc.txt --write .cache/companies.json
```

Compare the result with `diff -u data/companies_2014.json .cache/companies.json`. A difference in rendering can change a fingerprint. Inspect all differences before replacing a snapshot. A nonempty bilingual review queue gives a nonzero exit code even when selecting just one section. Written output is a candidate projection.

- Each input must contain main headings 1–921 in order, with `Section:` or `條：` at a line boundary. The combined input must include both first-schedule markers. The two separate files may instead stop after s.921.
- For each language the parser normalises whitespace and recurring page headers. The SHA-256 value covers NFC-normalised letters and numbers between headings, including any intervening editorial and division text. It is a change detector, with no guarantee against punctuation-only changes.
- The parser recognises selected English and Chinese phrases explicitly linking section numbers to the predecessor Ordinance. A numbered range, an implicit reference, a schedule, a Part or a differently worded cross-reference can lie outside its grammar. The same number with an alphabetic suffix remains a distinct section. A list of subsections with one section number contributes one number.
- The matched groups and remarks are generated separately in [CompaniesData.lean](../HKLaw/CompaniesData.lean). Their equality, counts and examples are expressed in Lean. Extraction and the legal reading remain external to those statements.

The source is credited to the Government of the Hong Kong Special Administrative Region, as reproduced in WIPO Lex. No full ordinance text is distributed.
