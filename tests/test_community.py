"""Contributions remain untrusted proposals until reviewed."""
from argparse import Namespace
from concurrent.futures import ThreadPoolExecutor
from contextlib import redirect_stdout
from copy import deepcopy
from io import StringIO
from pathlib import Path
import gzip
import json
import tempfile
import unittest
from unittest.mock import patch

from contribute import engine as e, work as w
from scripts import community, review_inbox, volunteer_library as lib


class CommunityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.cat=w.catalogue()
        cls.entries={p.stem:e.load_file(p) for p in (w.DIR/"entries").glob("*.json")}

    def test_all_anchors_have_a_fallback(self):
        summary=lib.validate(self.cat)
        self.assertEqual(summary["chapters"],3174)
        self.assertEqual(summary["reader_absent"],48438)
        self.assertEqual(summary["by_anchor"]["B"],160)
        self.assertIsNone(summary["meaning_complete"])
        self.assertEqual(len([t for t in w.tasks().values() if not t["worked"]]),15)
        for c,item in self.cat["chapters"].items():
            self.assertEqual(w.mark(item,"doc",None),"A")
            self.assertEqual(w.skeleton(self.cat,c,"doc","open",True)["source"],item["digest"])
        self.assertEqual(set(self.cat["chapters"]["A101"]["anchors"])&{f"BL{i}" for i in range(161)},
                         {f"BL{i}" for i in range(1,161)})

    def test_offline_text_keys(self):
        for cap,key,en,zh in [("59","s6BA_7_b_i","proprietor","東主"),("1014A","s3","election","選舉"),
                              ("1014A","app0_s3","ten clear days","10整天"),("A101","BL75","one half","二分之一"),
                              ("228","s37","Regulations","規例")]:
            r=w.record(self.cat,cap)
            self.assertIn(en,w.text(r,key,"en"))
            self.assertIn(zh,w.text(r,key,"zh"))
        self.assertEqual(w.record(self.cat,"228")["zh"]["keys"]["s37~1"][2],"paragraph")
        self.assertEqual(w.mark(self.cat["chapters"]["139B"],"s5A",None),"E")
        self.assertIn("fingerprint"," ".join(w.warnings(self.cat,"A101","BL24","B")))
        self.assertIn("currently operative"," ".join(w.warnings(self.cat,"103","doc","A")))
        self.assertIn("Pencil"," ".join(w.warnings(self.cat,"112","doc","A")))
        for cap in ("../x","23/..","A101\0","__proto__"):
            with self.assertRaises(ValueError):
                w.record(self.cat,cap)

    def test_asymmetric_subsection_layout_warns_in_keys_and_show(self):
        book = w.record(self.cat, "139B")
        message = "The Chinese subsection span ends before paragraph (a)"
        for call, args in (
            (w.listing, Namespace(cmd="keys", chapter="139B", prefix="s4AA", max=40)),
            (w.show, Namespace(chapter="139B", anchor="s4AA_1", task=None, any=False,
                               limit=2200, find=None)),
        ):
            with self.subTest(command=call.__name__), redirect_stdout(StringIO()) as out:
                call(self.cat, args)
                self.assertIn(message, out.getvalue())
                self.assertIn("paired parent s4AA.", out.getvalue())
        self.assertIsNone(w.subsection_layout_warning(book, "s4AA"))
        self.assertIsNone(w.subsection_layout_warning(book, "s4AA_2"))
        self.assertIsNone(w.subsection_layout_warning(book, "s4AA_1~1"))
        self.assertIn("English subsection span", w.subsection_layout_warning({
            "en": book["zh"], "zh": book["en"]
        }, "s4AA_1"))
        book["zh"]["keys"]["s4AA_a~1"] = book["zh"]["keys"].pop("s4AA_a")
        self.assertIsNone(w.subsection_layout_warning(book, "s4AA_1"))

    def test_asymmetric_layout_preserves_strict_quotation_spans(self):
        book = w.record(self.cat, "139B")
        quotes = {"en": w.text(book, "s4AA_1_a", "en"), "zh": w.text(book, "s4AA_a", "zh")}
        narrow = {**self.question("139B", "s4AA_1"), "quote": quotes}
        with self.assertRaisesRegex(ValueError, "exact zh quotation in 139B s4AA_1"):
            w.check(self.cat, narrow, True)
        parent = {**narrow, "anchor": "s4AA"}
        self.assertEqual(w.check(self.cat, parent, True)["quotes_matched"], ["en", "zh"])

    def test_source_checks_and_no_source(self):
        r=deepcopy(self.entries["statement"])
        self.assertEqual(w.check(self.cat,r,True)["quotes_matched"],["en","zh"])
        for key in ("source","version","release","credit","anchor","task","chapter"):
            with self.subTest(key=key),self.assertRaises(ValueError):
                w.check(self.cat,{**r,key:"wrong"},True)
        for lang in ("en","zh"):
            with self.assertRaises(ValueError):
                w.check(self.cat,{**r,"quote":{**r["quote"],lang:"an invented quote"}},True)
        with self.assertRaises(ValueError):
            w.checked_record(self.cat,"59",gzip.compress(b"{}"))
        q=self.question("59","s6BA")
        with patch.object(w,"record",return_value=None):
            self.assertEqual(w.check(self.cat,q)["quotes_matched"],[])
            self.assertEqual(w.check(self.cat,r)["source_check"],"unavailable")
            with self.assertRaisesRegex(ValueError,"No local text"):
                w.check(self.cat,r,True)
            with self.assertRaises(ValueError):
                w.check(self.cat,{**q,"anchor":"../../fake"})
            with self.assertRaisesRegex(ValueError,"No local text"):
                w.check(self.cat,q,True)
        with self.assertRaises(ValueError):
            w.mark(self.cat["chapters"]["59"],"sDOESNOTEXIST",w.record(self.cat,"59"))

    def test_both_languages_required_for_rules(self):
        r=deepcopy(self.entries["carry"])
        item=self.cat["chapters"]["139B"]
        r.update(chapter="139B",task="open",version=item["version"],anchor="s5A",source=item["digest"])
        with self.assertRaisesRegex(ValueError,"source question"):
            w.check(self.cat,r)
        q=self.question("139B","s5A")
        self.assertEqual(w.check(self.cat,q,True)["lean"],"not applicable")
        r=deepcopy(self.entries["attendance"])
        r["quote"]["en"]=""
        with self.assertRaises(ValueError):
            e.validate(r)

    def test_examples_and_lean_output(self):
        summary=w.read(community.REPORT)
        self.assertEqual(summary["worked_readings"],8)
        self.assertEqual(sum(len(x["tests"]) for x in self.entries.values()),55)
        for name,r in self.entries.items():
            receipt=w.check(self.cat,r,True)
            self.assertEqual(receipt["file_sha256"],summary["examples"][name]["file_sha256"])
            self.assertEqual(receipt["legal_review"],"pending")
            self.assertEqual(receipt["lean"],"not run")
        lean=e.render(sorted(self.entries.items()))
        self.assertEqual(lean,community.LEAN.read_text(encoding="utf-8"))
        self.assertEqual(lean.count("by decide +kernel"),len(self.entries))
        self.assertNotRegex(lean,r"\b(unsafe|sorry|admit|axiom|native_decide)\b")

    def test_unknown_and_exclusion(self):
        r=self.entries["statement"]
        t=r["tests"][0]
        for facts,expected in [({"scope":False},"outside"),({"scope":None},"unknown"),
                               ({"yesterday":True},"excluded"),({"yesterday":None},"unknown"),
                               ({"unable":False,"yesterday":None},"outside"),
                               ({"agent":True,"owner":None},"engaged")]:
            f={**t["facts"],**facts}
            self.assertEqual(e.outcome(r,{"facts":{k:v for k,v in f.items() if v is not None},"numbers":{}}),expected)
        self.assertIsNone(e.evaluate(["not","a"],{},{}))
        self.assertFalse(e.evaluate(["all","a","b"],{"a":False},{}))
        self.assertTrue(e.evaluate(["any","a","b"],{"a":True},{}))

    def test_integer_comparisons_and_bounds(self):
        for expr,expect in [(["atLeast","n",2],True),(["atMost","n",1],False),
                            (["equalTo","n",2],True),(["majority","n","d"],False),
                            (["share","n","d",1,2],True),(["atMostShare","n","d",1,2],True)]:
            e.variables(expr,{},{"n","d"},set())
            self.assertEqual(e.evaluate(expr,{},{"n":2,"d":4}),expect)
        for numbers in ({"n":0,"d":0},{"n":3,"d":2},{"n":1}):
            self.assertIsNone(e.evaluate(["majority","n","d"],{},numbers))
        for expr in (["share","n","d",2,1],["atLeast","n",True],["share","n","n",1,2],
                     ["majority","n"],["atLeast","n",-1],["op","a"],["not","a","b"]):
            with self.subTest(expr=expr),self.assertRaises(ValueError):
                e.variables(expr,{"a","b"},{"n","d"},set())

    def test_draft_trust_boundary(self):
        for alter in [lambda x:x.update(lean="#eval print"),lambda x:x.update(actor="John\n#eval 3"),
                      lambda x:x.update(when=["unknown","day"]),lambda x:x.update(mode="duty --"),
                      lambda x:x["facts"].update(scope="skip scope"),lambda x:x["facts"].update(dead="never used"),
                      lambda x:x["tests"][0]["facts"].update(day=1),lambda x:x["tests"][0].update(expect="outside"),
                      lambda x:x["tests"][0].update(facts={"scope":True}),
                      lambda x:x["tests"].append(x["tests"][0]),lambda x:x.update(tests=x["tests"][:2]),
                      lambda x:x.update(tests=[t for t in x["tests"] if t["expect"]!="excluded"])]:
            r=deepcopy(self.entries["statement"])
            alter(r)
            with self.assertRaises(ValueError):
                e.render([("candidate",r)])
        with self.assertRaises(ValueError):
            e.render([("not a name",self.entries["attendance"])])
        escaped=e.render([("candidate",{**self.entries["attendance"],"actor":'a" b\\c'})])
        self.assertIn(r'actor := "a\" b\\c"',escaped)

    def test_json_and_file_limits(self):
        with tempfile.TemporaryDirectory() as d:
            path=Path(d)/"bad.json"
            for b in (b'{"a":1,"\\u0061":2}',b"[]"+b" "*e.MAX_BYTES,b"\xff\xff",b"{}{}"):
                path.write_bytes(b)
                with self.assertRaises(ValueError):
                    e.load_file(path)
            path.write_bytes(b"{}")
            (path.parent/"link").symlink_to(path)
            with self.assertRaises(ValueError):
                e.load_file(path.parent/"link")

    def test_compact_input_must_still_fit_after_packing(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "compact.json"
            for r in [self.entries["statement"], self.question("59", "s6BA")]:
                compact = json.dumps(r, ensure_ascii=False, separators=(",", ":")).encode()
                path.write_bytes(compact)
                size = len(e.encoded(r))
                self.assertLess(len(compact), size)
                with patch.object(e, "MAX_BYTES", size - 1):
                    loaded = e.load_file(path)
                    with self.assertRaisesRegex(ValueError, "formatted JSON"):
                        w.check(self.cat, loaded, True)
                with patch.object(e, "MAX_BYTES", size):
                    self.assertEqual(w.check(self.cat, loaded, True)["legal_review"], "pending")

    def question(self,c,k):
        q=w.skeleton(self.cat,c,k,"open",True)
        q.update(pinpoint="printed heading",issue="Do both keys refer to the same text?",
                 example="A heading is repeated in an appendix.",resolve="Compare both printed locations.")
        return q

    def test_no_overwrite_and_no_silent_approval(self):
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d)
            q=self.question("59","s6BA")
            receipt=w.check(self.cat,q,True)
            path=folder/"q.json"
            w.write_once(path,e.encoded(q))
            with self.assertRaises(FileExistsError):
                w.write_once(path,b"changed")
            with patch.object(w,"pack_path",return_value=path):
                self.assertEqual(w.handoff(q,receipt),path)
                with self.assertRaises(ValueError):
                    w.handoff({**q,"issue":"a different question"},receipt)
            results=review_inbox.review(folder,True,False)
            self.assertEqual(results["pending"],1)
            self.assertEqual(results["items"][0]["legal_review"],"pending")
            (folder/"again.json").write_bytes(e.encoded(q))
            result = review_inbox.review(folder, True, False)
            self.assertEqual(result["pending"], 1)
            self.assertEqual(result["duplicates"], [{"file":"q.json","duplicate_of":"again.json"}])

    def test_examples_not_credited_as_submissions(self):
        with tempfile.TemporaryDirectory() as d:
            file=Path(d)/"proposal.json"
            r=self.entries["carry"]
            file.write_bytes(e.encoded(r))
            duplicate = review_inbox.review(file.parent, True, False)
            self.assertEqual(duplicate["pending"], 0)
            self.assertEqual(duplicate["duplicates"][0]["duplicate_of"], "carry.json")
            file.write_bytes(e.encoded({**r,"limit":"Consider an alternative reading of recognition."}))
            with patch.object(e,"verify_lean") as compile_rule:
                items=review_inbox.review(file.parent,True,True)["items"]
                self.assertEqual(items[0]["legal_review"],"pending")
                self.assertIn("carry.json",items[0]["also_at_anchor"])
                compile_rule.assert_called_once()

    def test_parallel_drafts_and_handoffs(self):
        q = self.question("1014A", "app0_s3")
        receipt = w.check(self.cat, q, True)
        with tempfile.TemporaryDirectory() as temp, patch.object(w, "DIR", Path(temp)):
            with ThreadPoolExecutor(max_workers=6) as workers:
                drafts = list(workers.map(lambda _: w.allocate_draft(q), range(12)))
                files = list(workers.map(lambda _: w.handoff(q, receipt), range(12)))
            self.assertEqual(len(set(drafts)), 12)
            self.assertEqual(len(set(files)), 1)
            self.assertIsNone(w.allocate_draft(q, automatic=True))
            self.assertTrue(all(e.load_file(path) == q for path in drafts + files))
            self.assertFalse(list(Path(temp).rglob("*.tmp")))
            self.assertIn(("1014A", "app0_s3"), w.occupied(self.cat)[0])
            with self.assertRaisesRegex(ValueError, "changed"):
                w.handoff({**q, "issue":"Another contributor's edit."}, receipt)

    def test_inbox_isolates_bad_files_duplicates_and_failed_proofs(self):
        def compile_batch(entries):
            if any(r["limit"] == "Challenge this reading." for _, r in entries):
                raise ValueError("Lean check failed\nsample failure")
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "a.json").write_text("not valid JSON")
            (folder / "b.json").write_bytes(e.encoded(self.entries["statement"]))
            for name, limit in [("c", "Challenge this reading."), ("d", "Check agent authority independently.")]:
                (folder / f"{name}.json").write_bytes(e.encoded({**self.entries["statement"], "limit":limit}))
            (folder / "e.json").write_bytes(e.encoded(self.question("59", "s6BA_7")))
            with patch.object(e, "verify_lean", side_effect=compile_batch):
                report = review_inbox.review(folder, True, True)
            self.assertEqual(report["pending"], 2)
            self.assertEqual(report["duplicates"][0]["file"], "b.json")
            self.assertEqual({p["file"] for p in report["problems"]}, {"a.json","c.json"})
            failed, passed, question = report["items"]
            self.assertEqual(failed["lean"], "failed")
            self.assertEqual(passed["lean"], "4.36.0 passed")
            self.assertIn("e.json", passed["also_at_anchor"])
            self.assertEqual(question["lean"], "not applicable")

    def test_private_material_blocked_in_rules_and_questions(self):
        for item in ("someone"+"@"+"example.invalid", "file:"+"///work/document",
                     "/"+"home"+"/example/report", "A"+"123456(7)", "sk-"+"x"*29):
            for r in ({**self.entries["statement"], "limit":item},
                      {**self.question("59","s6BA_7"), "example":item}):
                with self.assertRaisesRegex(ValueError, "private") as ctx:
                    w.check(self.cat, r, True)
                self.assertNotIn(item, str(ctx.exception))

    def test_excerpt_and_embedded_source(self):
        self.assertIn("Partial",w.excerpt("0123456789",5))
        self.assertIn("9",w.excerpt("0123456789",5,"9"))
        self.assertIn("No match",w.excerpt("0123456789",5,"absent"))
        self.assertIsNone(w.embedded(community.HTML,"622"))
        b=w.embedded(community.HTML,"59")
        self.assertEqual(w.checked_record(self.cat,"59",b)["chapter"],"59")
        with patch.object(w,"BOOK",community.HTML),patch.object(w,"LIBRARY",w.DIR/"missing"):
            c,k=w.pick(self.cat)
            self.assertIn(c,community.SAMPLES)
            self.assertIn(self.cat["chapters"][c]["anchors"][k],("P","N"))

    def test_instructions_present_in_kit(self):
        for p in ("JOIN.md","join.txt","contribute/AGENTS.md","skills/hk-law-contribute/SKILL.md"):
            self.assertIn("work.py",(w.ROOT/p).read_text(encoding="utf8"))
        self.assertTrue((w.ROOT/"skills/hk-law-contribute/agents/openai.yaml").exists())


if __name__=="__main__":
    unittest.main()
