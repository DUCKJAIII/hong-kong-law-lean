"""Small, data-only proposal language. Never evaluate submitted code or run a contributor's project."""
from __future__ import annotations

import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unicodedata

ROOT = Path(__file__).resolve().parents[1]
MAX_BYTES = 48000
COMPILER = "4.36.0"
MODES = "status duty power prohibition right principle procedure definition objective".split()
OUTCOMES = ("engaged", "outside", "unknown", "excluded")
IDENT = re.compile(r"[a-z][A-Za-z0-9]{0,38}")
BASE = "type release chapter anchor version source credit task pinpoint quote".split()
RULE = "actor mode action facts numbers when unless tests reason limit".split()
QUESTION = "issue example resolve".split()
LIMIT = 10**12
# Best-effort checks for common mistakes in a handoff. Reviewers still check prose.
PRIVATE_TEXT = re.compile(
    r"(?i)(?:file://|/(?:users|home)/[^/\s]+/|/(?:private/)?var/folders/[^/\s]+/|"
    r"[a-z]:[\\/]+users[\\/]+[^\\/\s]+[\\/]|~[/\\]|"
    r"[\w.+-]+@[a-z0-9-]+(?:\.[a-z0-9-]+)+|"
    r"(?<![a-z0-9])[a-z]{1,2}\d{6}\([\da]\)(?![a-z0-9])|"
    r"(?:gh[pousr]_|github_pat_|sk-(?:proj-)?|xox[bpar]-)[a-z0-9_-]{20,}|"
    r"-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----)"
)


def require(test, message):
    if not test:
        raise ValueError(message)


def line(value, name, low=1, high=512):
    require(isinstance(value, str) and low <= len(value.strip()) <= len(value) <= high and
            all(unicodedata.category(c)[0] != "C" and c not in "\u2028\u2029" for c in value),
            f"{name} needs a single line of {low} to {high} printable characters")
    require(not PRIVATE_TEXT.search(value), f"Remove possible private information from {name}")


def fields(obj, keys, where):
    require(type(obj) is dict, f"{where} must be an object")
    diff = set(obj) ^ set(keys)
    require(not diff, f"Check missing or extra fields in {where}: {sorted(diff)[:8]!r}")


def unique(items):
    result = {}
    for k, v in items:
        require(k not in result, f"Duplicate field {k!r}")
        result[k] = v
    return result


def load_file(path):
    path = Path(path)
    require(path.is_file() and not path.is_symlink(), "Expected a regular local JSON file")
    with path.open("rb") as f:
        raw = f.read(MAX_BYTES+1)
    require(len(raw) <= MAX_BYTES, "One proposal per file, limit 48,000 bytes")
    return json.loads(raw.decode("utf-8-sig"), object_pairs_hook=unique)


def encoded(obj):
    return (json.dumps(obj, ensure_ascii=False, indent=2, sort_keys=True, allow_nan=False) + "\n").encode()


def number(n):
    return type(n) is int and 0 <= n <= LIMIT


def variables(x, bools, nums, seen, depth=0):
    """Validate before computing or emitting anything."""
    require(depth <= 8, "Expression too deep")
    if type(x) is bool:
        return
    if isinstance(x, str):
        require(x in bools, f"Undeclared fact {x!r}")
        seen.add(x)
        return
    require(type(x) is list and 2 <= len(x) <= 15 and isinstance(x[0], str), "Expected a guard")
    op, *args = x
    if op in ("all","any","not"):
        require(len(args)==1 if op=="not" else len(args)>=2, f"Wrong number of operands for {op}")
        for a in args:
            variables(a,bools,nums,seen,depth+1)
        return
    if op in ("atLeast","atMost","equalTo"):
        require(len(args)==2 and number(args[1]), f"Expected a count and natural number for {op}")
        keys = args[:1]
    elif op in ("share","atMostShare"):
        require(len(args)==4 and number(args[2]) and number(args[3]) and
                0 < args[3] and args[2]<=args[3], "Invalid proportion")
        keys = args[:2]
    elif op=="majority":
        require(len(args)==2, "Expected two counts for majority")
        keys = args
    else:
        raise ValueError(f"Unknown operator {op!r}")
    require(all(isinstance(k,str) and k in nums for k in keys) and len(keys)==len(set(keys)),
            "Provide distinct declared numeric names")
    seen.update(keys)


def combine(values, all_of):
    if (not all_of) in values:
        return not all_of
    return None if None in values else all_of


def evaluate(x, facts, numbers):
    if type(x) is bool:
        return x
    if isinstance(x, str):
        return facts.get(x)
    op, *args = x
    if op in ("any","all"):
        return combine([evaluate(a,facts,numbers) for a in args],op=="all")
    if op == "not":
        a = evaluate(args[0],facts,numbers)
        return None if a is None else not a
    n = numbers.get(args[0])
    if n is None:
        return None
    if op=="atLeast":
        return n>=args[1]
    if op=="atMost":
        return n<=args[1]
    if op=="equalTo":
        return n==args[1]
    d = numbers.get(args[1])
    if d is None or not d or n>d:
        return None
    if op=="majority":
        return n*2>d
    return (n*args[3] >= d*args[2]) if op=="share" else (n*args[3] <= d*args[2])


def outcome(r, t):
    facts, nums = t["facts"],t["numbers"]
    match = combine([facts.get("scope"),evaluate(r["when"],facts,nums)],True)
    if match is False:
        return "outside"
    ex = evaluate(r["unless"],facts,nums)
    if match is None or ex is None:
        return "unknown"
    return "excluded" if ex else "engaged"


def validate(r):
    require(type(r) is dict and r.get("type") in ("rule","question"), "Choose rule or question")
    # A compact input can grow beyond the reader's limit when packed for handoff.
    require(len(encoded(r)) <= MAX_BYTES, "Shorten the formatted JSON to 48,000 bytes")
    rule = r["type"]=="rule"
    fields(r, BASE+(RULE if rule else QUESTION), "proposal")
    for k in BASE:
        if k!="quote":
            line(r[k],k,1,300 if k=="credit" else 180)
    fields(r["quote"], ("en","zh"),"quote")
    for lang,low in (("en",10),("zh",4)):
        if rule or r["quote"][lang]!="":
            line(r["quote"][lang],f"quote.{lang}",low,500)
    if not rule:
        for k in QUESTION:
            line(r[k],k,6,750)
        return
    for k in ("actor","action","mode","reason","limit"):
        line(r[k],k,6 if k in ("reason","limit") else 1,750)
    require(r["mode"] in MODES, "Use a listed mode")
    bools,nums = r["facts"],r["numbers"]
    for d in (bools,nums):
        require(type(d) is dict, "Facts and numbers are dictionaries of definitions")
        for k,v in d.items():
            require(IDENT.fullmatch(k) and k!="scope", f"Invalid or reserved input name {k!r}")
            line(v,k,4,280)
    names = set(bools)|set(nums)
    require(not set(bools)&set(nums) and 1 <= len(names) <= 18,"Use 1–18 distinct input names")
    seen = set()
    for k in ("when","unless"):
        require(len(json.dumps(r[k],separators=(",",":")))<=1600, f"Shorten {k} or split the reading")
        variables(r[k],bools,nums,seen)
    require(seen==names, f"Unused inputs: {sorted(names-seen)}")
    tests = r["tests"]
    require(type(tests) is list and 3<=len(tests)<=18, "Provide 3–18 test cases")
    scenarios = set()
    outcomes = set()
    for idx,t in enumerate(tests,1):
        fields(t,["facts","numbers","expect","note"],f"test {idx}")
        line(t["note"],f"test {idx} note",3,320)
        require(type(t["facts"]) is dict and type(t["numbers"]) is dict and t["expect"] in OUTCOMES,
                f"Invalid test {idx}")
        require(all((k=="scope" or k in bools) and type(v) is bool for k,v in t["facts"].items())
                and all(k in nums and number(n) for k,n in t["numbers"].items()),
                f"Invalid inputs for test {idx}")
        signature = encoded([t["facts"],t["numbers"]])
        require(signature not in scenarios, f"Repeated inputs in test {idx}")
        scenarios.add(signature)
        result = outcome(r,t)
        require(result==t["expect"],f"Test {idx}: model gives {result}, expected {t['expect']}")
        if t["facts"].get("scope") is True:
            outcomes.add(result)
    need = set(OUTCOMES[:3] if r["unless"] is False else OUTCOMES)
    require(need<=outcomes, "With scope true, include: " + ", ".join(sorted(need-outcomes)))


def string(s):
    # Call only after validation. JSON and Lean agree for single-line text without controls.
    return json.dumps(s, ensure_ascii=False)


def guard(x):
    if type(x) is bool:
        return ".yes" if x else ".no"
    if isinstance(x,str):
        return f"(.fact {string(x)})"
    op, *args = x
    if op in ("all","any"):
        return f"(.{op} [" + ", ".join(guard(a) for a in args) + "])"
    if op=="not":
        return f"(.neg {guard(args[0])})"
    return f"(.{op} " + " ".join(string(a) for a in args) + ")"


def pairs(d):
    return "[" + ", ".join(f"({string(k)}, {string(v)})" for k,v in sorted(d.items())) + "]"


def render(entries, audit=False):
    """Generate proof obligations from validated data only, never from submitted Lean snippets."""
    lines = ["import HKLaw.Community", "", "/- Generated from conditional readings. Check the cited evidence separately. -/",
             "namespace HKLaw.Community.Examples", "open Charter", ""]
    for name,r in entries:
        validate(r)
        require(r["type"]=="rule" and re.fullmatch("[a-z][A-Za-z0-9]{0,48}",name), "Invalid example")
        lines.append(f"def {name} : Reading where")
        for k in ("chapter","anchor","version","pinpoint","actor","mode","action"):
            field = "edition" if k=="version" else k
            value = "."+r[k] if k=="mode" else string(r[k])
            lines.append(f"  {field} := {value}")
        lines.extend([f'  condition := {guard(r["when"])}', f'  exception := {guard(r["unless"])}', ""])
        tests = [f'    ({{ facts := {pairs(t["facts"])}, numbers := {pairs(t["numbers"])} }}, .{t["expect"]})'
                 for t in r["tests"]]
        lines.extend([f"def {name}Cases : List (World × Outcome) :=", "  [\n"+",\n".join(tests)+" ]", "",
                      "set_option maxHeartbeats 2000000 in",
                      f"theorem {name}_checked :",
                      f"    {name}Cases.all (fun c => {name}.eval c.1 == c.2) = true := by decide +kernel", ""])
        if audit:
            lines.append(f"#print axioms {name}_checked")
    return "\n".join([*lines,"end HKLaw.Community.Examples",""])


def verify_lean(entries):
    """Use only trusted modules and a fresh temp directory. Do not load a submitted project."""
    local = ROOT / ".cache/lean/bin/lean"
    exe = str(local) if local.is_file() else shutil.which("lean")
    require(exe, "No Lean compiler found. Data checks can run without --lean.")
    content = render(entries, audit=True)
    with tempfile.TemporaryDirectory(prefix="hklaw-") as tmp:
        cwd = Path(tmp)
        (cwd/"HKLaw").mkdir()
        (cwd/"lean-toolchain").write_text(f"leanprover/lean4:v{COMPILER}\n",encoding="utf-8")
        env = {**os.environ, "LEAN_PATH":tmp, "LEAN_SRC_PATH":tmp}
        def run(*args):
            proc = subprocess.run([exe,*args],capture_output=True,text=True,encoding="utf-8",cwd=cwd,
                                  env=env,timeout=120,stdin=subprocess.DEVNULL)
            require(proc.returncode==0, ("Lean check failed\n"+proc.stdout+proc.stderr)[:1600])
            return proc.stdout
        require(run("--version").startswith(f"Lean (version {COMPILER},"),f"Use Lean {COMPILER}")
        for name in ("Basic","Charter","Community"):
            path = Path(f"HKLaw/{name}.lean")
            shutil.copyfile(ROOT/path,cwd/path)
            run("-o",str(path.with_suffix(".olean")),str(path))
        (cwd/"Proposal.lean").write_text(content,encoding="utf-8")
        log = run("Proposal.lean")
        require(not re.search(r"sorryAx|ofReduceBool|ofReduceNat",log) and
                all(f"{key}_checked" in log for key,_ in entries), "Unexpected proof report")
        return log.strip()
