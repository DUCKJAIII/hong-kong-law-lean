/* Numerical and review models shared by the offline site and Node tests.
   Legal interpretations and facts are inputs. See the matching Lean files. */
(function (root, factory) {
  "use strict";
  if (typeof module !== "undefined" && module.exports) module.exports = factory();
  else root.HKModel = factory();
})(globalThis, function () {
  "use strict";

  // Keep all additions and multiplications exact in JS, including hourly rates.
  function naturals(...numbers) {
    if (numbers.some(n => !Number.isSafeInteger(n) || n < 0 || n > 2_000_000_000)) {
      throw new RangeError("Expected a non-negative whole number up to 2,000,000,000");
    }
  }

  function booleans(...values) {
    if (values.some(value => typeof value !== "boolean")) throw new TypeError("Expected a Boolean fact");
  }

  function vote(ecPresent, otherPresent, ecYes, otherYes) {
    naturals(ecPresent, otherPresent, ecYes, otherYes);
    const sane = ecPresent <= 40 && otherPresent <= 50 && ecYes <= ecPresent && otherYes <= otherPresent;
    const present = ecPresent + otherPresent;
    const yes = ecYes + otherYes;
    const quorum = sane && present >= 45 && present <= 90;
    const needed = n => Math.floor(n / 2) + 1;
    return {
      sane, present, yes, quorum,
      overall: needed(present), ecNeeded: needed(ecPresent), otherNeeded: needed(otherPresent),
      government: quorum && 2 * yes > present,
      member: quorum && 2 * ecYes > ecPresent && 2 * otherYes > otherPresent,
    };
  }

  function ceNomination(sectors) {
    if (sectors.length !== 5) throw new RangeError("Five sectors required");
    naturals(...sectors);
    return sectors.every(n => n >= 15 && n <= 300) && sectors.reduce((a, b) => a + b, 0) >= 188;
  }

  function ceVote(n) {
    naturals(n);
    return 750 < n && n <= 1500;
  }

  function read(role, source, target) {
    booleans(source, target);
    if (role === "ground") return source && target;
    if (role === "consequence") return source;
    return null;
  }

  function alternativeHoliday(role, covered, days, excluded, proper, hours) {
    naturals(days, hours);
    booleans(excluded, proper);
    return read(role, covered, days >= 1 && days <= 60 && !excluded && proper && hours >= 48);
  }

  function termination(role, complied6, complied7, otherwise, sum) {
    naturals(sum);
    booleans(complied6, complied7, otherwise);
    return read(role, !complied6 && !complied7 && otherwise, complied7) ? sum : null;
  }

  function firstFour(a, b, c, d) {
    naturals(a, b, c, d);
    return a >= 1020 && b >= 1020 && c >= 1020 && (d >= 1020 || a + b + c + d >= 4080);
  }

  function leave(years) {
    naturals(years);
    return years === 0 ? 0 : Math.min(14, 7 + Math.max(years - 2, 0));
  }

  function sick(months) {
    naturals(months);
    return Math.min(120, 2 * Math.min(months, 12) + 4 * Math.max(months - 12, 0));
  }

  function wage(oldMinutes, newMinutes, payCents) {
    naturals(oldMinutes, newMinutes, payCents);
    const minimum60 = 4210 * oldMinutes + 4310 * newMinutes;
    const due60 = Math.max(minimum60 - 60 * payCents, 0);
    return { minimum60, due60, topUp: Math.floor((due60 + 59) / 60) };
  }

  function day(d) {
    if (typeof d !== "string" || !/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/.test(d)) return null;
    const [y, m, n] = d.split("-").map(Number);
    const leap = y % 4 === 0 && (y % 100 !== 0 || y % 400 === 0);
    const ends = [0, 31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (!y || m < 1 || m > 12 || n < 1 || n > ends[m]) return null;
    return y * 10000 + 100 * m + n;
  }

  function timeline(data, date) {
    const when = day(date);
    if (when === null || when > day(data.until)) return null;
    const entries = data.entries.filter(row => row.start <= when && (row.stop === null || when < row.stop));
    const events = data.events.filter(row => row[0] <= date);
    return { entries, events, anthem: when >= 20200612, newAnnexes: when >= 20210331,
      seventh: when >= 20220101, commenced: when >= 19970701 };
  }

  // Input facts are assumed to be about precisely the situation in the selected case.
  function review(item, facts, until) {
    const asOf = day(facts.asOf);
    if (asOf === null) return ["invalid_date", null];
    if (asOf > day(until)) return ["outside_snapshot", null];
    const when = facts.event ? day(facts.event) : null;
    const start = day(item.date);
    if (facts.event && (when === null || when > asOf)) return ["invalid_date", null];
    if (item.kind === "pending" && facts.pending === true && when !== null && when >= start)
      return ["invalid_date", null];
    if (asOf < start) return ["consult_historical_text", null];
    const first = item.candidates[0];
    if (item.kind === "textualAmendment") return ["amendment_recorded", first];
    if (item.kind === "pending" && facts.pending === true) return ["express_redirect", first];
    if (item.kind === "multiple") {
      if (facts.meeting === "accounts78")
        return ["specific_saving_with_modification", "Cap. 32 s.111(1),(5),(6) as modified"];
      if (facts.meeting === "subsequent") return ["specified_successor", "Cap. 622 s.610"];
      return ["multiple_candidates", null];
    }
    if (item.kind === "noticeSaving" || item.kind === "saving") {
      if (when !== null && when < start) return ["specific_saving", item.old];
      if (item.kind === "noticeSaving" && when !== null &&
          [facts.reenacted, facts.context, facts.temporal_fit].every(f => f === true))
        return ["corresponding_provision", first];
    }
    return ["review_required", null];
  }

  // Toy equations in Definitions.lean. They say nothing about an employee's legal status.
  function solutions(mode, evidence) {
    booleans(evidence);
    const pairs = [[false, false], [false, true], [true, false], [true, true]];
    if (mode === "mutual") return pairs.filter(([a, b]) => a === b && b === a);
    if (mode === "grounded")
      return pairs.filter(([a, b]) => a === (evidence || b) && b === (evidence && a));
    if (mode === "negative") return pairs.filter(([a, b]) => a === !b && b === a);
    throw new Error("Unknown equation family");
  }

  function articles(data, query) {
    const q = String(query).trim().toLowerCase();
    if (/^\d+$/.test(q)) return data.filter(a => a.article === Number(q));
    return data.filter(a => !q || a.en.toLowerCase().includes(q) || a.tc.includes(q));
  }

  return Object.freeze({ vote, ceNomination, ceVote, read, alternativeHoliday, termination, firstFour,
    leave, sick, wage, day, timeline, review, solutions, articles });
});
