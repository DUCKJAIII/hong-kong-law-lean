import HKLaw.Community

/- Generated from conditional readings. Check the cited evidence separately. -/
namespace HKLaw.Community.Examples
open Charter

def annualMeeting : Reading where
  chapter := "1014A"
  anchor := "s3"
  edition := "2025-08-24"
  pinpoint := "reg. 3, main text"
  actor := "Election of lay representatives to the church council"
  mode := .procedure
  action := "The election must take place at the annual church meeting of the church concerned."
  condition := (.all [(.fact "council"), (.fact "layElection")])
  exception := .no

def annualMeetingCases : List (World × Outcome) :=
  [
    ({ facts := [("council", true), ("layElection", true), ("scope", true)], numbers := [] }, .engaged),
    ({ facts := [("council", true), ("layElection", false), ("scope", true)], numbers := [] }, .outside),
    ({ facts := [("layElection", true), ("scope", true)], numbers := [] }, .unknown) ]

set_option maxHeartbeats 2000000 in
theorem annualMeeting_checked :
    annualMeetingCases.all (fun c => annualMeeting.eval c.1 == c.2) = true := by decide +kernel

def applyAgain : Reading where
  chapter := "59"
  anchor := "s6BA_9"
  edition := "2023-04-28"
  pinpoint := "s. 6BA(9)"
  actor := "Relevant person to whom the relevant certificate was issued"
  mode := .duty
  action := "Apply to the Commissioner as soon as reasonably practicable for a replacement relevant certificate in the same terms."
  condition := (.all [(.fact "unexpired"), (.any [(.fact "lost"), (.fact "defaced"), (.fact "destroyed")])])
  exception := (.fact "ceased")

def applyAgainCases : List (World × Outcome) :=
  [
    ({ facts := [("ceased", false), ("defaced", false), ("destroyed", false), ("lost", true), ("scope", true), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("ceased", false), ("defaced", true), ("destroyed", false), ("lost", false), ("scope", true), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("ceased", false), ("defaced", false), ("destroyed", true), ("lost", false), ("scope", true), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("ceased", false), ("defaced", false), ("destroyed", false), ("lost", true), ("scope", true), ("unexpired", false)], numbers := [] }, .outside),
    ({ facts := [("ceased", false), ("defaced", false), ("destroyed", false), ("lost", false), ("scope", true), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("ceased", true), ("defaced", false), ("destroyed", false), ("lost", true), ("scope", true), ("unexpired", true)], numbers := [] }, .excluded),
    ({ facts := [("defaced", false), ("destroyed", false), ("lost", true), ("scope", true), ("unexpired", true)], numbers := [] }, .unknown) ]

set_option maxHeartbeats 2000000 in
theorem applyAgain_checked :
    applyAgainCases.all (fun c => applyAgain.eval c.1 == c.2) = true := by decide +kernel

def attendance : Reading where
  chapter := "A101"
  anchor := "BL75"
  edition := "1997-07-01"
  pinpoint := "Article 75, first sentence"
  actor := "Legislative Council meeting"
  mode := .status
  action := "The attendance count meets the constitutional lower bound for quorum."
  condition := (.share "present" "members" 1 2)
  exception := .no

def attendanceCases : List (World × Outcome) :=
  [
    ({ facts := [("scope", true)], numbers := [("members", 90), ("present", 45)] }, .engaged),
    ({ facts := [("scope", true)], numbers := [("members", 90), ("present", 44)] }, .outside),
    ({ facts := [("scope", true)], numbers := [("present", 45)] }, .unknown),
    ({ facts := [("scope", true)], numbers := [("members", 91), ("present", 46)] }, .engaged),
    ({ facts := [("scope", true)], numbers := [("members", 90), ("present", 91)] }, .unknown),
    ({ facts := [("scope", true)], numbers := [("members", 0), ("present", 0)] }, .unknown) ]

set_option maxHeartbeats 2000000 in
theorem attendance_checked :
    attendanceCases.all (fun c => attendance.eval c.1 == c.2) = true := by decide +kernel

def carry : Reading where
  chapter := "59"
  anchor := "s6BA_7"
  edition := "2023-04-28"
  pinpoint := "s. 6BA(7)(a)"
  actor := "Relevant person employed at the relevant industrial undertaking"
  mode := .duty
  action := "Carry the relevant certificate or an equivalent document while at work at this undertaking."
  condition := (.all [(.fact "day"), (.fact "employed"), (.fact "issued"), (.fact "unexpired"), (.fact "atWork")])
  exception := .no

def carryCases : List (World × Outcome) :=
  [
    ({ facts := [("atWork", true), ("day", true), ("employed", true), ("issued", true), ("scope", true), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("atWork", true), ("day", false), ("employed", true), ("issued", true), ("scope", true), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("atWork", true), ("day", true), ("employed", true), ("scope", true), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("atWork", true), ("day", true), ("employed", true), ("issued", true), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("atWork", false), ("day", true), ("employed", true), ("issued", true), ("scope", true), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("atWork", true), ("day", true), ("employed", true), ("issued", true), ("scope", true), ("unexpired", false)], numbers := [] }, .outside),
    ({ facts := [("atWork", true), ("day", true), ("employed", true), ("issued", true), ("scope", true)], numbers := [] }, .unknown) ]

set_option maxHeartbeats 2000000 in
theorem carry_checked :
    carryCases.all (fun c => carry.eval c.1 == c.2) = true := by decide +kernel

def employerDemand : Reading where
  chapter := "59"
  anchor := "s6BA_7"
  edition := "2023-04-28"
  pinpoint := "s. 6BA(7)(b)(i)"
  actor := "Relevant person employed at the relevant industrial undertaking"
  mode := .duty
  action := "Produce the relevant certificate on this demand, subject to paragraph (c)."
  condition := (.all [(.fact "day"), (.fact "employed"), (.fact "issued"), (.fact "unexpired"), (.any [(.fact "owner"), (.fact "agent")])])
  exception := (.fact "unable")

def employerDemandCases : List (World × Outcome) :=
  [
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("agent", false), ("day", false), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("owner", true), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("unable", false), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("agent", true), ("day", true), ("employed", true), ("issued", true), ("owner", false), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", false), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .excluded),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unexpired", true)], numbers := [] }, .unknown) ]

set_option maxHeartbeats 2000000 in
theorem employerDemand_checked :
    employerDemandCases.all (fun c => employerDemand.eval c.1 == c.2) = true := by decide +kernel

def laterProduction : Reading where
  chapter := "59"
  anchor := "s6BA_7"
  edition := "2023-04-28"
  pinpoint := "s. 6BA(7)(d)"
  actor := "Relevant person employed at the relevant industrial undertaking"
  mode := .duty
  action := "Produce the relevant certificate at that place and within that period."
  condition := (.all [(.fact "day"), (.fact "employed"), (.fact "issued"), (.fact "unexpired"), (.fact "officer"), (.fact "unable"), (.fact "place"), (.fact "period"), (.fact "placeFair"), (.fact "periodFair")])
  exception := .no

def laterProductionCases : List (World × Outcome) :=
  [
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("period", true), ("periodFair", true), ("place", true), ("placeFair", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("day", false), ("employed", true), ("issued", true), ("officer", true), ("period", true), ("periodFair", true), ("place", true), ("placeFair", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("day", true), ("employed", true), ("officer", true), ("period", true), ("periodFair", true), ("place", true), ("placeFair", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("period", true), ("periodFair", true), ("place", true), ("placeFair", true), ("unable", true), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("period", true), ("place", true), ("placeFair", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("period", true), ("periodFair", true), ("place", true), ("placeFair", false), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("period", false), ("periodFair", true), ("place", true), ("placeFair", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", false), ("period", true), ("periodFair", true), ("place", true), ("placeFair", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .outside) ]

set_option maxHeartbeats 2000000 in
theorem laterProduction_checked :
    laterProductionCases.all (fun c => laterProduction.eval c.1 == c.2) = true := by decide +kernel

def officerDemand : Reading where
  chapter := "59"
  anchor := "s6BA_7"
  edition := "2023-04-28"
  pinpoint := "s. 6BA(7)(b)(ii)"
  actor := "Relevant person employed at the relevant industrial undertaking"
  mode := .duty
  action := "Produce the relevant certificate on the occupational safety officer’s demand, subject to paragraph (d)."
  condition := (.all [(.fact "day"), (.fact "employed"), (.fact "issued"), (.fact "unexpired"), (.fact "officer")])
  exception := (.fact "unable")

def officerDemandCases : List (World × Outcome) :=
  [
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .engaged),
    ({ facts := [("day", false), ("employed", true), ("issued", true), ("officer", true), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("day", true), ("employed", true), ("officer", true), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("unable", false), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", false), ("scope", true), ("unable", false), ("unexpired", true)], numbers := [] }, .outside),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .excluded),
    ({ facts := [("day", true), ("employed", true), ("issued", true), ("officer", true), ("scope", true), ("unexpired", true)], numbers := [] }, .unknown) ]

set_option maxHeartbeats 2000000 in
theorem officerDemand_checked :
    officerDemandCases.all (fun c => officerDemand.eval c.1 == c.2) = true := by decide +kernel

def statement : Reading where
  chapter := "59"
  anchor := "s6BA_7"
  edition := "2023-04-28"
  pinpoint := "s. 6BA(7)(c)"
  actor := "Relevant person employed at the relevant industrial undertaking"
  mode := .duty
  action := "In the subsection (8) register state that the certificate was issued and is unexpired, with the other particulars required by that register."
  condition := (.all [(.fact "day"), (.fact "employed"), (.fact "issued"), (.fact "unexpired"), (.any [(.fact "owner"), (.fact "agent")]), (.fact "unable")])
  exception := (.fact "yesterday")

def statementCases : List (World × Outcome) :=
  [
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", true), ("unexpired", true), ("yesterday", false)], numbers := [] }, .engaged),
    ({ facts := [("agent", false), ("day", false), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", true), ("unexpired", true), ("yesterday", false)], numbers := [] }, .outside),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("owner", true), ("scope", true), ("unable", true), ("unexpired", true), ("yesterday", false)], numbers := [] }, .unknown),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("unable", true), ("unexpired", true), ("yesterday", false)], numbers := [] }, .unknown),
    ({ facts := [("agent", true), ("day", true), ("employed", true), ("issued", true), ("owner", false), ("scope", true), ("unable", true), ("unexpired", true), ("yesterday", false)], numbers := [] }, .engaged),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", true), ("unexpired", true), ("yesterday", true)], numbers := [] }, .excluded),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", false), ("scope", true), ("unable", true), ("unexpired", true), ("yesterday", false)], numbers := [] }, .outside),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", true), ("unexpired", true)], numbers := [] }, .unknown),
    ({ facts := [("agent", false), ("day", true), ("employed", true), ("issued", true), ("owner", true), ("scope", true), ("unable", false), ("unexpired", true), ("yesterday", false)], numbers := [] }, .outside) ]

set_option maxHeartbeats 2000000 in
theorem statement_checked :
    statementCases.all (fun c => statement.eval c.1 == c.2) = true := by decide +kernel

end HKLaw.Community.Examples
