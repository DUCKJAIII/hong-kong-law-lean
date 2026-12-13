"use strict";

// Read generated worlds exactly as printed for hkrules --batch.
const fs = require("node:fs");
const { evaluate } = require("../site/rules.js");
require("../site/rule-data.js");
const cases = fs.readFileSync(0, "utf8").trimEnd().split("\n");
const results = cases.map(row => {
  const [idx, ...data] = row.split("\t");
  const rule = globalThis.HK_RULES[Number(idx)];
  const world = { facts: Object.create(null), numbers: Object.create(null) };
  for (const item of data) {
    const [key, value] = item.split("=");
    if (value === "true" || value === "false") world.facts[key] = value === "true";
    else world.numbers[key] = value;
  }
  return evaluate(rule, world);
});
process.stdout.write(results.join("\n") + "\n");
