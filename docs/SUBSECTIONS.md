# Which subsection does the text mean? · 條文指哪一款？

[2014 section index](COMPANIES.md) · [Structural data](../data/subsections_2014.json) ·
[Python audit](../scripts/subsections.py) · [Offline tests](../tests/test_subsections.py)

**A pair of arrows can be quite ordinary.** In [Cap. 622, s. 5(1)–(2)](https://www.cr.gov.hk/en/companies_ordinance/docs/part1-e.pdf#page=12),
subsection (1) points to the resolution described in (2). Subsection (2) describes
the resolution for the purpose of (1). Both languages contain both directions.
The same pattern of reciprocal links appears in **152 pairs across 78 sections**.
Finding two arrows gives a reader a place to start. It cannot establish a
[logical contradiction](DEFINITIONS.md).

**雙向引用可以有很平常的用途。** 《公司條例》第 5(1) 條提到第 (2) 款所指的
決議，第 (2) 款再說明為施行第 (1) 款而指明的是哪種決議。兩種文本共有
**152 對**相互引用的款項，分布於 **78 條**。單憑相互引用，無法斷定條文有矛盾。

## What was checked · 核對範圍

The input is the [2014 Companies Ordinance rendering in WIPO Lex record 15683](https://www.wipo.int/wipolex/en/legislation/details/15683).
The pilot asks whether **an explicit numeric reference within a main section
can be matched to a subsection label in that same section**. It also compares
the two lists of targets by source subsection. A link is the triple
`(section, source subsection, target subsection)`. For example, `(5, 1, 2)`
counts once as a distinct link even when the text mentions (2) twice.

| Within the retained sample · 保留樣本 | English | 繁體中文 |
| --- | ---: | ---: |
| Sections containing references · 有引用的條數 | 573 | 573 |
| Source subsections · 引用來源款數 | 1,349 | 1,349 |
| Numeric occurrences, including repetitions · 款號出現次數 | 1,986 | 2,003 |
| Distinct directed links · 不重複的有向引用 | 1,857 | 1,858 |
| Distinct links missing a local target label · 找不到同條目標款號 | 0 | 0 |

There are **1,855 shared links**. Five source subsections give different sets of
numbers. A further 13 have the same set with different repetition counts.
Zero missing labels is a result about the retained matches only. An existing
number could still be the wrong target. The audit does not decide commencement,
legal effect or equivalence of the language texts.

本例只核對 2014 年存檔中明確提及同條款號的句式。中英文本共有 **1,855 項**
相同的有向引用。五個來源款的目標款號不同，另有十三個只差重複次數。所有保留的
目標款號都能在同條找到，但這無法確定引述是否恰當，也不代表兩種文本的意思相同。

## Five differences worth reading · 五處值得細讀的差異

The Companies Registry links below open the **2012 enactment** for comparison.
The audit preserves the observed 2014 rendering, including its gaps. The two
sources can have different dates and presentation. For a case on a particular
date, check the applicable [HKeL version of Cap. 622](https://www.elegislation.gov.hk/hk/cap622).

| Source | English targets | 中文目標款號 | What explains the match result |
| --- | --- | --- | --- |
| 219(2) | — | 1 | [English p. 12](https://www.cr.gov.hk/en/companies_ordinance/docs/part5-e.pdf#page=12) refers back to “that period”. [Chinese p. 12](https://www.cr.gov.hk/tc/companies_ordinance/docs/part5-c.pdf#page=12) identifies (1) explicitly. |
| 262(2) | — | 1 | The same contrast between an implicit period and a numbered reference recurs on p. 46 in [English](https://www.cr.gov.hk/en/companies_ordinance/docs/part5-e.pdf#page=46) and [Chinese](https://www.cr.gov.hk/tc/companies_ordinance/docs/part5-c.pdf#page=46). |
| 303(1) | 4 | 3, 4 | At (b)(ii) the English rendering has a reference word with no following number. The [enacted English text, p. 11](https://www.cr.gov.hk/en/companies_ordinance/docs/part6-e.pdf#page=11), includes (3) there. |
| 369(3) | 1 | — | [English p. 21](https://www.cr.gov.hk/en/companies_ordinance/docs/part9-e.pdf#page=21) gives a subsection path. The [Chinese text, p. 21](https://www.cr.gov.hk/tc/companies_ordinance/docs/part9-c.pdf#page=21), ends the path in 條. This pilot requires 款. |
| 388(4) | 3 | — | The [Chinese text, p. 42](https://www.cr.gov.hk/tc/companies_ordinance/docs/part9-c.pdf#page=42), uses (3)(c)款 without the leading 第 required by this grammar. Compare [English p. 42](https://www.cr.gov.hk/en/companies_ordinance/docs/part9-e.pdf#page=42). |

Repetition has its own explanation in **445(3)**. The [English text](https://www.cr.gov.hk/en/companies_ordinance/docs/part9-e.pdf#page=94)
states the pair (1), (2) once before two branches. The
[Chinese text](https://www.cr.gov.hk/tc/companies_ordinance/docs/part9-c.pdf#page=95)
repeats both numbers within each branch. The two distinct links agree.

第 219(2) 及 262(2) 條的英文以代詞回指有關期間。第 303(1) 條存檔英文有一處
看不到款號，對照制定時的文本可見 (3)。第 369(3) 條中文以「條」結尾，第 388(4)
條沒有「第」字，均超出本例所用的句式。第 445(3) 條則因中文在兩個分支重複
列出兩個款號，出現次數有別。這些發現有助覆核文本和擷取方法。

## How the sample was narrowed · 篩選方法

1. **Establish the section boundaries.** Require main headings 1–921 in order
   and stop before Schedule 1. Mask paired double quotation marks and Chinese
   corner quotes before looking for labels. Ignore the heading and commencement
   remarks before the first label. The section index includes provisions marked
   as awaiting commencement in that edition.
2. **Check the labels independently.** A candidate label follows a sentence
   boundary, a 2014 heading date, a recognised commencement remark or the start
   of a section. Require matching, consecutive labels from (1) in both texts.
   The English rendering has incomplete closing parentheses at 73(3) and
   116(3), the Chinese at 300(2) and 341(10). Withhold all four sections in
   both languages. This leaves 776 numbered sections with **3,333 paired
   labels** and 141 sections with no detected subsection labels.
3. **Recognise explicit forms.** Match `subsection (n)`, `subsections (n) and (m)`,
   `第(n)款` and coordinated variants. In `subsection (2)(a) or (b)` only
   one numeric parent is written. Paragraphs and subparagraphs are left
   unchecked. Ignore bare parentheses, `this subsection`, citations in the
   form `section 10(2)` and other unrecognised syntax.
4. **Check scope before counting.** If either language shows a recognised
   qualifier, a numeric range, or a match after a note marker, withhold that
   whole source subsection in both languages. The scope filters caught
   [5(3), predecessor context](https://www.cr.gov.hk/en/companies_ordinance/docs/part1-e.pdf#page=12),
   [85(1), Schedule 2](https://www.cr.gov.hk/en/companies_ordinance/docs/part3-e.pdf#page=8),
   [751(1), section 750](https://www.cr.gov.hk/en/companies_ordinance/docs/part15-e.pdf#page=8)
   and [774(3), Banking Ordinance](https://www.cr.gov.hk/en/companies_ordinance/docs/part16-e.pdf#page=3).
   The note filter caught 170(3), 360(2) and 750(6). This deliberately drops
   some genuine local references too. A withheld source can still be a target
   if its label was established.
5. **Compare retained matches.** Count repeated numbers, distinct directed
   links and reciprocal pairs separately. A reciprocal pair requires both
   directions in both languages and counts once. The grammar may miss an
   unusual qualifier or accept a number in the wrong context. There has been
   no exhaustive manual classification.

先核對正文第 1 至 921 條，剔除附表及引號內的文字。四條因款號括號殘缺而暫不
採用。另有七個來源款涉及他處條文、附表或附註等語境，兩種文本均不計其引文。
如第 (2)(a) 或 (b) 款，只計明列的一次 (2)，不核對段或節。

## Reproduce the report · 重現結果

Run from the project root with Python 3.10 or later. These checks work offline.

```sh
python3 scripts/subsections.py
python3 scripts/subsections.py --section 303
python3 -m unittest discover -s tests -p 'test_subsections.py'
```

Section output gives repeated `[source, target]` pairs, exclusions and
differences. The snapshot stores candidate numbers before applying paired
exclusions. Use the report for final counts. Exit code 1 denotes a retained
target absent from the local label list. Input errors return 2. Differences
between languages remain visible even when all target numbers exist.

To regenerate, use the [same two rendered inputs](COMPANIES.md#reproduce-the-audit)
with the Schedule 1 headings present, or pass a complete combined HTML file
with `--html`. Keep these source files outside version control.

```sh
python3 scripts/subsections.py --extract .cache/co-en.txt .cache/co-tc.txt --write .cache/subsections.json
diff -u data/subsections_2014.json .cache/subsections.json
```

The audit checks the ordered letter-and-number fingerprints against
[the companion index](../data/companies_2014.json). A separate SHA-256
`render_hashes` entry covers each language’s normalised section bodies in
order, each followed by a zero byte. It preserves changes to punctuation
such as a missing parenthesis. Compare those hashes and the structural rows
after re-extraction. The offline report cannot revalidate the text against
the source without a new extraction.

Source credit goes to the Government of the Hong Kong Special Administrative
Region, as reproduced by WIPO Lex. This repository stores structural data only.
