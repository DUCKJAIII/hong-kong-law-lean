"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const { spawnSync } = require("node:child_process");
const M = require("../site/model.js");
const { data, results, compare } = require("../scripts/compare.cjs");
const D = data();

test("Every possible attendance and support count in the 40 + 50 model", () => {
  let combinations = 0, gov = 0, member = 0, govMin = 91, splitMin = 91, maxFail = 0, restrictedFail = 0;
  for (let a = 0; a <= 40; a++) for (let b = 0; b <= 50; b++) {
    for (let x = 0; x <= a; x++) for (let y = 0; y <= b; y++) {
      const v = M.vote(a, b, x, y);
      combinations++;
      // Independent formulation by integer thresholds, including absent voting groups.
      if (v.government !== (a + b >= 45 && x + y >= Math.floor((a + b) / 2) + 1) ||
          v.member !== (a + b >= 45 && x >= Math.floor(a / 2) + 1 && y >= Math.floor(b / 2) + 1) ||
          (v.member && !v.government)) throw new Error(JSON.stringify({a, b, x, y, v}));
      if (v.government) { gov++; govMin = Math.min(govMin, x + y); }
      if (v.member) { member++; splitMin = Math.min(splitMin, x + y); }
      else {
        maxFail = Math.max(maxFail, x + y);
        if (y < b) restrictedFail = Math.max(restrictedFail, x + y);
      }
    }
  }
  assert.deepEqual({combinations, gov, member, govMin, splitMin, maxFail, restrictedFail},
    {combinations: 1141686, gov: 468023, member: 228620, govMin: 23, splitMin: 24,
      maxFail: 70, restrictedFail: 69});
});

test("Two 19 June 2024 divisions and the 8 May 2022 support count", () => {
  assert.equal(M.vote(36,49,14,26).member, false);
  assert.equal(M.vote(37,49,29,35).member, true);
  assert.equal(M.ceVote(1416), true);
  assert.deepEqual([750, 751, 1500, 1501].map(M.ceVote), [false, true, true, false]);
  assert.equal(M.ceNomination([128,15,15,15,15]), true);
  assert.equal(M.ceNomination([129,15,15,15,14]), false);
  assert.equal(M.ceNomination([127,15,15,15,15]), false);
  assert.throws(() => M.ceNomination([300]), RangeError);
});

test("Impossible tallies fail even if the total vote looks large", () => {
  for (const args of [[41,50,38,49], [40,51,33,45], [39,50,40,42], [40,40,20,45]]) {
    const v = M.vote(...args);
    assert.ok(!v.sane && !v.government && !v.member);
  }
  assert.equal(M.vote(0,50,0,40).member, false);
});

test("Ground, consequence, outside the binary distinction", () => {
  for (const s of [true,false]) for (const t of [true,false]) {
    const ground = M.read("ground", s, t), consequence = M.read("consequence", s, t);
    assert.equal(ground !== consequence, s && !t);
    assert.equal(M.read("scope", s, t), null);
    assert.equal(M.read("review", s, t), null);
  }
  assert.notEqual(M.read("ground", false, true), M.read("procedure", false, true));
  assert.throws(() => M.read("ground", null, true), TypeError);
});

test("Cap. 57 s.39(2A) notice and exclusion boundaries", () => {
  for (const days of [0,1,59,60,61]) for (const hours of [47,48,49])
    for (const excluded of [true,false]) for (const proper of [true,false]) {
      const desired = [1,59,60].includes(days) && hours !== 47 && !excluded && proper;
      assert.equal(M.alternativeHoliday("ground", true, days, excluded, proper, hours), desired);
      assert.equal(M.alternativeHoliday("consequence", true, days, excluded, proper, hours), true);
    }
});

test("No s.8A(1) result differs from a hypothetical sum of zero", () => {
  for (const a of [true,false]) for (const b of [true,false]) for (const c of [true,false]) {
    assert.equal(M.termination("ground", a,b,c,0), null);
    assert.equal(M.termination("consequence", a,b,c,0), (!a && !b && c) ? 0 : null);
  }
  assert.equal(M.termination("consequence", false,false,true,12345), 12345);
});

test("Same two-way graph can admit zero, one or two Boolean solutions", () => {
  for (const e of [true,false]) {
    assert.deepEqual(M.solutions("grounded", e), [[e,e]]);
    assert.deepEqual(M.solutions("mutual", e), [[false,false],[true,true]]);
    assert.deepEqual(M.solutions("negative", e), []);
  }
  assert.equal(D.definitions.review.length, 3);
  assert.equal(D.definitions.withoutScope.length, 2);
});

test("First four new-employment weeks and accrual limits", () => {
  const boundary = [0, 960, 1019, 1020, 1021, 1079, 1080, 2500, 4080];
  for (const a of boundary) for (const b of boundary) for (const c of boundary) for (const d of boundary)
    assert.equal(M.firstFour(a,b,c,d), Math.min(a,b,c) >= 1020 && a+b+c+d >= 4080);
  assert.deepEqual([0,1,2,3,8,9,10].map(M.leave), [0,7,7,8,13,14,14]);
  let balance = 0;
  for (let i = 0; i <= 144; i++) {
    assert.equal(M.sick(i), balance);
    balance = Math.min(balance + (i < 12 ? 2 : 4), 120);
  }
});

test("Whole-cent supplement is exact and minimal across the rate change", () => {
  assert.deepEqual([1100000,990000,953330,858000].map(pay => M.wage(0,14040,pay).topUp),
    [0,18540,55210,150540]);
  for (let a = 0; a < 121; a++) for (let b = 0; b < 121; b++)
    for (const pay of [0, 71, 72, 4210, 4260, 4310, 8520, 20000]) {
      const w = M.wage(a,b,pay), floor = 4210n*BigInt(a) + 4310n*BigInt(b);
      assert.ok(60n * BigInt(pay + w.topUp) >= floor);
      assert.ok(w.topUp === 0 || 60n * BigInt(pay + w.topUp - 1) < floor);
    }
});

test("Date validity, listing, local commencement and first Council term are distinct", () => {
  const at = d => M.timeline(D.timeline, d);
  for (const d of ["", "0000-01-01", "2026-02-29", "2025-06-31", "2026-13-01",
    "2026-1-1", "1900-02-29", "2027-01-01"]) assert.equal(at(d), null);
  assert.equal(at("2000-02-29").entries.length, 11);
  assert.equal(at("1997-06-30").entries.length, 0);
  assert.equal(at("1997-07-01").entries.length, 10);
  assert.equal(at("2017-11-04").anthem, false);
  assert.equal(at("2017-11-04").entries.some(r => r.name === "anthem"), true);
  assert.equal(at("2020-06-12").anthem, true);
  assert.equal(at("2021-03-30").newAnnexes, false);
  assert.equal(at("2021-03-31").newAnnexes, true);
  assert.equal(at("2021-03-31").seventh, false);
  assert.equal(at("2022-01-01").seventh, true);
  assert.equal(at(D.timeline.until).entries.length, 14);
});

test("Continuity decisions match the Python reviewer across fact patterns", () => {
  const f = [];
  const add = (id, input) => f.push([id, {asOf:"2014-04-01", ...input}]);
  for (const item of D.continuity) for (const asOf of ["2008-07-10", "2008-07-11", "2014-03-02",
    "2014-03-03", "2027-01-01"]) add(item.id, {asOf});
  for (const event of [null, "2014-03-02", "2014-03-03", "2014-03-31"]) {
    add("deregistration", {event});
    const options = [null, false, true];
    for (const reenacted of options) for (const context of options) for (const temporal_fit of options)
      add("notice", {event, reenacted, context, temporal_fit});
    for (const pending of options) for (const id of ["registration", "registrationFee", "certificateFee"])
      if (!pending || !event || event < "2014-03-03") add(id, {event, pending});
  }
  for (const meeting of [null,"accounts78","subsequent"]) add("agm", {meeting});
  const code = [
    "import json,sys", "from scripts.continuity import review,civil_date", "out=[]",
    "for name, facts in json.load(sys.stdin):",
    '    facts["as_of"] = civil_date(facts.pop("asOf"))',
    '    if facts.get("event"): facts["event"] = civil_date(facts["event"])',
    "    result=review(name,**facts)", '    out.append([result["status"],result["suggested_text"]])',
    "print(json.dumps(out))",
  ].join("\n");
  const check = spawnSync(process.env.HKLAW_PYTHON || "python3", ["-c", code],
    { cwd: require("node:path").join(__dirname, ".."), input: JSON.stringify(f), encoding: "utf8" });
  assert.equal(check.status, 0, check.stderr);
  const expected = JSON.parse(check.stdout);
  const actual = f.map(([id, facts]) => M.review(D.continuity.find(row => row.id === id), facts, D.timeline.until));
  assert.deepEqual(actual, expected);
});

test("Article search is bilingual with exact numeric selection", () => {
  assert.equal(M.articles(D.articles,"53")[0].article, 53);
  assert.equal(M.articles(D.articles,"1").length, 1);
  assert.ok(M.articles(D.articles,"法").length > 10);
  assert.ok(M.articles(D.articles,"executive").length > 3);
  assert.equal(M.articles(D.articles,"161").length, 0);
  assert.equal(M.articles(D.articles,"").length, 160);
  assert.equal(D.citations.length, 24);
});

test("The output comparator detects an altered result", () => {
  const observations = results(D);
  assert.equal(Object.keys(observations).length, 17);
  assert.deepEqual(observations.catalogue, [160,24,31,32]);
  assert.deepEqual(observations.local, [1351,1986,2003]);
  assert.deepEqual(observations.archive, [47,97,15,7]);
  observations.votes[0][1] = true;
  assert.throws(() => compare(observations), assert.AssertionError);
});

test("Invalid model inputs cannot silently become matches", () => {
  for (const n of [null, true, -1, .25, NaN, Infinity, Number.MAX_SAFE_INTEGER, "42"]) {
    assert.throws(() => M.firstFour(n,1020,1020,1020), RangeError);
    assert.throws(() => M.wage(0,n,0), RangeError);
  }
});
