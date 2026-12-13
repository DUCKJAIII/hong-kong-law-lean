"""Exercise the compiled local CLI. Called after lake build by scripts/check.sh."""
import json
from pathlib import Path
import subprocess

binary = Path(__file__).resolve().parents[1] / ".lake/build/bin/hknorms"


def read(*args):
    return json.loads(subprocess.check_output([binary, *args]))


def check(condition):
    if not condition:
        raise ValueError("Unexpected result in the local pattern viewer")


def test():
    check(set(read("--paths","622","s107")) == {"s107_1","s107_2"})
    s = read("--inspect","622","s107_2")
    check((s["form"],s["days_after"],s["positions_en_tc"]) == ("duty",15,[1113,1119]))
    check(s["without_review"] is None and s["hypothetical"] is None)
    a = read("--hypothetical","622","s107_2")["hypothetical"]
    check(a["conforms_if_performed"] is True and a["conforms_if_omitted"] is False)
    b = read("--hypothetical","622","s107_1")["hypothetical"]
    check(b["conforms_if_performed"] is None and b["conforms_if_omitted"] is None)
    c = read("--hypothetical","1","s3@38ad796f852a38068f1d4bfb")["hypothetical"]
    check(c["age_test_at_18"] is True and c["member_if_condition_false"] is False)
    check(read("--inspect","1014A","s3")["form"] == "duty")
    for params in [("--inspect","511","s48_3"), ("--paths","622","s107_21"),
                   ("--inspect","622","s107"), ("--inspect","1","s3@bad")]:
        result = subprocess.run([binary,*params],capture_output=True)
        check(result.returncode != 0 and not result.stdout and b"paired pattern" in result.stderr)
    print("Local Lean lookups passed, including withheld, partial and missing paths.")


if __name__ == "__main__":
    test()
