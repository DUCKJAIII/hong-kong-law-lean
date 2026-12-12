#!/usr/bin/env node
"use strict";

const assert = require("node:assert/strict");
const fs = require("node:fs");
const M = require("../site/model.js");
const vm = require("node:vm");

function data() {
  const context = { window: {} };
  vm.runInNewContext(fs.readFileSync(require.resolve("../site/data.js"), "utf8"), context);
  return JSON.parse(JSON.stringify(context.window.HKLAW));
}

function results(d = data()) {
  const marked = d.companies.report.en.not_yet_in_operation;
  const dates = ["1997-06-30", "1997-07-01", "1998-11-04", "2005-10-27",
    "2017-11-04", "2020-06-30", "2024-02-29", "2026-02-29", "2027-01-01"];
  const votes = [[40,50,20,50], [40,50,21,50], [40,50,20,49], [20,25,10,13],
    [20,25,11,13], [20,24,20,24], [36,49,14,26], [37,49,29,35], [41,49,20,45]];
  return {
    votes: votes.map(args => { const v = M.vote(...args); return [v.government, v.member]; }),
    selection: [750, 751, 1416, 1501].map(M.ceVote),
    nomination: [[128,15,15,15,15], [129,15,15,15,14]].map(M.ceNomination),
    readings: ["ground", "consequence", "procedure", "review"].map(r => M.read(r, true, false)),
    vacant: ["ground", "consequence"].map(r => M.read(r, true, false)),
    alternative: [47,48,49].map(h => M.alternativeHoliday("ground", true, 60, false, true, h)),
    sum: [M.termination("ground", false, false, true, 12345),
      M.termination("consequence", false, false, true, 12345),
      M.termination("consequence", false, false, true, 0)],
    hours: [M.firstFour(1080,1020,1020,960), M.firstFour(1080,1020,1020,959),
      M.firstFour(960,1020,1020,1080)],
    leave: Array.from({length: 13}, (_, i) => M.leave(i)),
    sick: Array.from({length: 42}, (_, i) => M.sick(i)),
    pay: [1100000,990000,953330,858000].map(w => M.wage(0, 14040, w).topUp),
    splitMinute: [[0,1,71],[60,60,8520],[60,0,4000],[0,60,4520]].map(a => M.wage(...a).topUp),
    list: dates.map(date => M.timeline(d.timeline, date)?.entries.length ?? null),
    saved: ["2014-03-02", "2014-03-03", null].map(event =>
      M.review(d.continuity.find(c => c.id === "notice"),
        {asOf: "2014-04-01", event, reenacted: true, context: true, temporal_fit: true},
        d.timeline.until)[0] === "specific_saving"),
    catalogue: [d.articles.length, d.citations.length,
      ...[0,1].map(i => d.citations.reduce((n, c) => n + c.mentions[i], 0))],
    local: [d.subsections.groups.length, ...[3,4].map(k =>
      d.subsections.groups.reduce((count,row) => count + row[k].length,0))],
    archive: [d.companies.rows.length, d.companies.rows.flatMap(r => r.en).length,
      marked.whole.length, marked.partial.length],
  };
}

function compare(actual) {
  const expected = results();
  assert.deepEqual(actual, expected);
  return Object.keys(expected).length;
}

if (require.main === module) {
  if (process.argv.length !== 3) throw new Error("Usage: node scripts/compare.cjs path/to/results.json");
  const count = compare(JSON.parse(fs.readFileSync(process.argv[2], "utf8")));
  console.log(count + " groups of Lean outputs agree with the offline explorer.");
}
module.exports = { data, results, compare };
