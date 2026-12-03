#!/usr/bin/env python3
"""Tests for bin/upstream-news, the dated read-back of the upstream repository (BL-135 part 1).

The defect it answers (S455): a Phase 0 compared comment COUNTS with a stored baseline and missed four
maintainer replies, dated 2026-11-26 20:19:17Z to 20:19:22Z, for about 23 hours. The tool lists what is
NEW by date, author and time, so "new" is read and never compared. These tests replay that day from
fixtures shaped like the GitHub REST responses (no network), and pin the properties the replay needs:

  * every event by someone other than the operator is listed, in time order, with author and time;
  * the operator's own events are counted per thread, never listed (they are known);
  * `since` is inclusive (GitHub's own `since` is), so an event AT the boundary prints;
  * an edited comment and a review are events; subscribed / mentioned are not;
  * a description edit is an event with its editor (GitHub's edit history), so a maintainer editing our
    pull request is read, not inferred;
  * a thread updated in the window with no dated event beside it is reported, not dropped;
  * a failed read exits 3 and never prints the all-clear line (a zero needs a positive control).

Stdlib unittest. Canonical-only, like the tool: not in bin/_manifest.py.
"""
import importlib.machinery
import importlib.util
import io
import sys
import unittest
from pathlib import Path

sys.dont_write_bytecode = True

REPO = Path(__file__).resolve().parent.parent
TOOL = REPO / "bin" / "upstream-news"


def load():
    loader = importlib.machinery.SourceFileLoader("upstream_news", str(TOOL))
    spec = importlib.util.spec_from_loader("upstream_news", loader)
    mod = importlib.util.module_from_spec(spec)
    loader.exec_module(mod)
    return mod


UN = load()

REPO_NAME = "KJ5HST/methodology"
API = "https://api.github.com/repos/" + REPO_NAME
HTML = "https://github.com/" + REPO_NAME
ME = "rmsharp"
GIT_NAME = "R. Mark Sharp"
MAINT = "KJ5HST"


def thread(n, *, pr=False, state="open", created, updated, closed=None, user=ME, title=None):
    t = {"number": n, "state": state, "created_at": created, "updated_at": updated, "closed_at": closed,
         "user": {"login": user}, "title": title or ("title of #%d" % n),
         "html_url": "%s/%s/%d" % (HTML, "pull" if pr else "issues", n)}
    if pr:
        t["pull_request"] = {"url": "%s/pulls/%d" % (API, n)}
    return t


def comment(n, cid, user, assoc, created, updated=None, body="a comment"):
    return {"id": cid, "issue_url": "%s/issues/%d" % (API, n), "user": {"login": user},
            "author_association": assoc, "created_at": created, "updated_at": updated or created,
            "body": body, "html_url": "%s/issues/%d#issuecomment-%d" % (HTML, n, cid)}


def tl(event, at, actor=None, **extra):
    e = {"event": event, "created_at": at}
    if actor is not None:
        e["actor"] = {"login": actor}
    e.update(extra)
    return e


# The S455 day, rebuilt: his four replies at 20:19:17Z to 20:19:22Z, one issue closed, one pull request
# opened by the operator later, a pull-request description edited by the operator (no timeline event).
THREADS = [
    thread(100, created="2026-11-01T00:05:00Z", updated="2026-11-26T20:19:17Z", user=MAINT),
    thread(95, created="2026-10-15T22:00:00Z", updated="2026-11-28T15:51:25Z", user=MAINT),
    thread(93, state="closed", created="2026-10-10T10:00:00Z", updated="2026-11-26T20:19:19Z",
           closed="2026-11-26T20:19:19Z"),
    thread(96, pr=True, created="2026-10-24T23:00:00Z", updated="2026-11-29T00:04:56Z"),
    thread(104, pr=True, created="2026-11-30T19:46:01Z", updated="2026-11-30T19:46:01Z"),
]
COMMENTS = [
    comment(100, 9001, MAINT, "OWNER", "2026-11-26T20:19:17Z", body="Design call: warn.\nSecond line."),
    comment(93, 9002, MAINT, "OWNER", "2026-11-26T20:19:18Z", body="Closing: fixed in the trimmer."),
    comment(95, 9003, MAINT, "OWNER", "2026-11-26T20:19:21Z", body="Yes, please open it."),
    comment(96, 9004, MAINT, "OWNER", "2026-11-26T20:19:22Z", body="No rebase needed."),
    comment(96, 9005, ME, "COLLABORATOR", "2026-10-31T20:39:05Z", body="old comment, out of the window"),
]
TIMELINES = {
    100: [tl("referenced", "2026-11-25T05:00:00Z", ME), tl("subscribed", "2026-11-26T21:00:00Z", MAINT)],
    95: [tl("referenced", "2026-11-28T22:33:33Z", ME), tl("referenced", "2026-11-28T22:33:34Z", ME),
         tl("cross-referenced", "2026-11-28T15:51:24Z", ME), tl("mentioned", "2026-11-28T15:51:30Z", MAINT)],
    93: [tl("closed", "2026-11-26T20:19:19Z", MAINT)],
    96: [],
    104: [tl("cross-referenced", "2026-11-30T19:46:02Z", ME)],
}
SINCE = "2026-11-26T00:00:00Z"


def collect(since=SINCE, **over):
    args = dict(since=since, me={ME, GIT_NAME}, threads=THREADS, comments=COMMENTS, review_comments=[],
                timelines=TIMELINES, edits={})
    args.update(over)
    return UN.collect(**args)


class TestTheS455Replay(unittest.TestCase):
    """The day the count-comparison missed his replies, replayed: all of them must be listed."""

    def test_every_maintainer_event_of_the_day_is_listed_with_author_and_time(self):
        rep = collect()
        others = [(e["time"], e["number"], e["event"], e["actor"]) for e in rep["others"]]
        self.assertEqual(others, [
            ("2026-11-26T20:19:17Z", 100, "commented", MAINT),
            ("2026-11-26T20:19:18Z", 93, "commented", MAINT),
            ("2026-11-26T20:19:19Z", 93, "closed", MAINT),
            ("2026-11-26T20:19:21Z", 95, "commented", MAINT),
            ("2026-11-26T20:19:22Z", 96, "commented", MAINT),
        ])

    def test_association_and_link_ride_each_listed_event(self):
        first = collect()["others"][0]
        self.assertEqual(first["assoc"], "OWNER")
        self.assertTrue(first["url"].endswith("#issuecomment-9001"), first["url"])
        self.assertEqual(first["kind"], "issue")

    def test_a_pull_request_is_named_as_one(self):
        e = [e for e in collect()["others"] if e["number"] == 96][0]
        self.assertEqual(e["kind"], "pull request")

    def test_the_boundary_is_inclusive(self):
        # GitHub's own `since` is inclusive, and S454's receipt noted the query returned his comment
        # AT the boundary. An event at exactly `since` prints.
        rep = collect(since="2026-11-26T20:19:22Z")
        self.assertEqual([(e["number"], e["event"]) for e in rep["others"]], [(96, "commented")])

    def test_a_window_after_the_replies_lists_nothing_by_others(self):
        rep = collect(since="2026-11-27T00:00:00Z")
        self.assertEqual(rep["others"], [])

    def test_the_old_comment_outside_the_window_is_absent(self):
        ids = [e["url"] for e in collect()["others"] + [x for v in collect()["mine"].values() for x in v]]
        self.assertFalse(any("9005" in u for u in ids))


class TestTheOperatorsOwnEvents(unittest.TestCase):
    def test_own_events_are_counted_per_thread_not_listed_among_others(self):
        rep = collect()
        self.assertTrue(all(e["actor"] not in (ME, GIT_NAME) for e in rep["others"]))
        self.assertEqual(sorted(rep["mine"]), [95, 104])
        self.assertEqual(len(rep["mine"][95]), 3)  # two referenced + one cross-referenced
        self.assertEqual(len(rep["mine"][104]), 1 + 1)  # cross-referenced + the 'opened' event

    def test_a_thread_opened_in_the_window_is_an_event(self):
        opened = [e for e in collect()["mine"][104] if e["event"] == "opened"]
        self.assertEqual(len(opened), 1)
        self.assertEqual(opened[0]["time"], "2026-11-30T19:46:01Z")

    def test_a_thread_opened_by_someone_else_is_listed_among_others(self):
        t = thread(110, created="2026-11-30T10:00:00Z", updated="2026-11-30T10:00:00Z", user="stranger")
        rep = collect(threads=THREADS + [t])
        self.assertIn((110, "opened", "stranger"),
                      [(e["number"], e["event"], e["actor"]) for e in rep["others"]])

    def test_the_git_user_name_counts_as_the_operator_for_commit_events(self):
        tls = dict(TIMELINES)
        tls[104] = [dict(event="committed", author={"name": GIT_NAME, "date": "2026-11-30T20:00:00Z"}),
                    dict(event="committed", author={"name": "Someone Else", "date": "2026-11-30T20:05:00Z"})]
        rep = collect(timelines=tls)
        self.assertEqual([(e["event"], e["actor"]) for e in rep["others"] if e["number"] == 104],
                         [("committed", "Someone Else")])


class TestWhatCountsAsAnEvent(unittest.TestCase):
    def test_subscribed_and_mentioned_are_not_events(self):
        names = {e["event"] for e in collect()["others"]}
        self.assertNotIn("subscribed", names)
        self.assertNotIn("mentioned", names)

    def test_a_comment_edited_after_the_window_opened_is_an_edit_event(self):
        c = comment(95, 9100, MAINT, "OWNER", "2026-11-01T00:00:00Z", updated="2026-11-30T08:00:00Z")
        rep = collect(since="2026-11-29T00:00:00Z", comments=[c])
        self.assertEqual([(e["event"], e["time"]) for e in rep["others"]],
                         [("comment edited", "2026-11-30T08:00:00Z")])

    def test_a_review_is_an_event_with_its_state(self):
        tls = dict(TIMELINES)
        tls[96] = [tl("reviewed", "2026-11-29T12:00:00Z", None, state="changes_requested",
                      user={"login": MAINT}, author_association="OWNER", submitted_at="2026-11-29T12:00:00Z",
                      body="Please split this.")]
        tls[96][0].pop("created_at")
        rep = collect(since="2026-11-29T00:00:00Z", timelines=tls)
        got = [(e["event"], e["actor"], e["time"]) for e in rep["others"]]
        self.assertEqual(got, [("reviewed (changes_requested)", MAINT, "2026-11-29T12:00:00Z")])

    def test_an_inline_review_comment_is_an_event(self):
        rc = {"id": 77, "pull_request_url": "%s/pulls/96" % API, "user": {"login": MAINT},
              "author_association": "OWNER", "created_at": "2026-11-29T13:00:00Z",
              "updated_at": "2026-11-29T13:00:00Z", "body": "nit", "html_url": HTML + "/pull/96#r77"}
        rep = collect(since="2026-11-29T00:00:00Z", review_comments=[rc])
        self.assertIn((96, "review comment", MAINT),
                      [(e["number"], e["event"], e["actor"]) for e in rep["others"]])

    def test_a_force_push_and_a_rename_are_events(self):
        tls = dict(TIMELINES)
        tls[96] = [tl("head_ref_force_pushed", "2026-11-29T14:00:00Z", MAINT),
                   tl("renamed", "2026-11-29T14:01:00Z", MAINT, rename={"from": "a", "to": "b"})]
        rep = collect(since="2026-11-29T00:00:00Z", timelines=tls)
        self.assertEqual([e["event"] for e in rep["others"]], ["head_ref_force_pushed", "renamed"])

    def test_two_events_of_one_kind_in_the_same_second_are_both_listed(self):
        # Found by S469 comparing two runs of the tool: events were de-duplicated on (time, thread, kind,
        # actor, link), and once a page-less event linked its thread, two labels applied in the same second
        # collapsed into one. A maintainer's event must never be hidden by another that looks like it.
        tls = dict(TIMELINES)
        tls[96] = [tl("labeled", "2026-11-29T14:00:00Z", MAINT, label={"name": "bug"}),
                   tl("labeled", "2026-11-29T14:00:00Z", MAINT, label={"name": "wontfix"})]
        rep = collect(since="2026-11-29T00:00:00Z", timelines=tls)
        self.assertEqual(sorted(e["detail"] for e in rep["others"] if e["event"] == "labeled"),
                         ["bug", "wontfix"])

    def test_the_operators_same_second_events_are_all_counted(self):
        tls = dict(TIMELINES)
        tls[95] = [dict(tl("referenced", "2026-11-28T22:33:34Z", ME), commit_id="%040d" % i) for i in range(5)]
        rep = collect(since="2026-11-28T00:00:00Z", timelines=tls)
        self.assertEqual(len([e for e in rep["mine"][95] if e["event"] == "referenced"]), 5)

    def test_events_are_in_time_order(self):
        times = [e["time"] for e in collect()["others"]]
        self.assertEqual(times, sorted(times))


class TestDescriptionEdits(unittest.TestCase):
    EDIT_96 = {96: [{"time": "2026-11-29T00:04:56Z", "actor": ME}]}

    def test_the_operators_own_edit_is_counted_and_explains_the_update(self):
        rep = collect(since="2026-11-28T00:00:00Z", edits=self.EDIT_96)
        self.assertEqual(rep["touched"], [])
        self.assertEqual([e["event"] for e in rep["mine"][96]], ["description edited"])

    def test_the_maintainers_edit_of_our_description_is_listed_among_others(self):
        edits = {96: [{"time": "2026-11-29T00:04:56Z", "actor": MAINT}]}
        rep = collect(since="2026-11-28T00:00:00Z", edits=edits)
        self.assertEqual([(e["number"], e["event"], e["actor"], e["time"]) for e in rep["others"]],
                         [(96, "description edited", MAINT, "2026-11-29T00:04:56Z")])

    def test_an_edit_before_the_window_is_not_an_event(self):
        edits = {96: [{"time": "2026-11-13T20:09:33Z", "actor": MAINT}]}
        self.assertEqual(collect(edits=edits)["others"], collect()["others"])

    def test_the_creation_revision_is_not_an_edit(self):
        # GitHub records the first revision of a body at creation; the 'opened' event already says it.
        edits = {104: [{"time": "2026-11-30T19:46:01Z", "actor": ME}]}
        self.assertEqual(len(collect(edits=edits)["mine"][104]), 2)  # cross-referenced + opened, as before

    def test_a_duplicate_revision_record_counts_once(self):
        edits = {96: self.EDIT_96[96] * 2}
        self.assertEqual(len(collect(since="2026-11-28T00:00:00Z", edits=edits)["mine"][96]), 1)


class TestTouchedWithNoDatedEvent(unittest.TestCase):
    def test_a_description_edit_leaves_a_thread_updated_with_no_event_beside_it(self):
        touched = collect(since="2026-11-28T00:00:00Z")["touched"]
        self.assertEqual([(t["number"], t["time"]) for t in touched], [(96, "2026-11-29T00:04:56Z")])

    def test_a_thread_whose_update_an_event_explains_is_not_reported(self):
        touched = {t["number"] for t in collect()["touched"]}
        for n in (100, 95, 93, 104):
            self.assertNotIn(n, touched, n)

    def test_a_thread_not_updated_in_the_window_is_not_reported(self):
        self.assertEqual(collect(since="2026-12-01T00:00:00Z")["touched"], [])


class TestRendering(unittest.TestCase):
    def render(self, **over):
        rep = collect(**over)
        return UN.render(rep, repo=REPO_NAME, since=over.get("since", SINCE), since_note="given as --since",
                         me_label="%s (git name %s)" % (ME, GIT_NAME),
                         counts={"threads": len(THREADS), "listed": 104, "comments": len(COMMENTS),
                                 "review_comments": 0, "timelines": len(THREADS), "edits": 3},
                         read_at="2026-11-30T21:00:00Z")

    def test_a_listed_event_carries_time_number_kind_author_and_a_marker(self):
        text = self.render()
        line = [l for l in text.splitlines() if "2026-11-26T20:19:21Z" in l][0]
        for part in ("#95", "issue", "commented", MAINT, "OWNER", "***", "Yes, please open it."):
            self.assertIn(part, line)

    def test_a_multi_line_comment_prints_as_one_trimmed_line(self):
        line = [l for l in self.render().splitlines() if "2026-11-26T20:19:17Z" in l][0]
        self.assertIn("Design call: warn. Second line.", line)

    def test_an_empty_window_says_so_and_still_prints_what_was_read(self):
        text = self.render(since="2026-11-27T00:00:00Z")
        self.assertIn("nothing by anyone but you", text)
        self.assertIn("read: %d threads" % len(THREADS), text)
        self.assertIn("3 description edit records", text)
        self.assertIn("read at 2026-11-30T21:00:00Z", text)

    def test_a_nonempty_window_never_prints_the_all_clear(self):
        self.assertNotIn("nothing by anyone but you", self.render())

    def test_the_header_states_the_window_and_the_operator(self):
        text = self.render()
        self.assertIn("2026-11-26T00:00:00Z", text)
        self.assertIn("you: " + ME, text)

    def test_the_touched_section_is_printed_when_it_has_rows(self):
        text = self.render(since="2026-11-28T00:00:00Z")
        self.assertIn("no dated event", text)
        self.assertIn("#96", text)


class TestSinceParsing(unittest.TestCase):
    def test_a_full_timestamp_passes_through(self):
        self.assertEqual(UN.parse_since("2026-11-26T20:19:22Z"), "2026-11-26T20:19:22Z")

    def test_a_date_means_the_start_of_that_day_utc(self):
        self.assertEqual(UN.parse_since("2026-11-26"), "2026-11-26T00:00:00Z")

    def test_junk_is_refused(self):
        for bad in ("yesterday", "2026-13-01", "2026-11-26T25:00:00Z", "", "2026-11-26 20:19"):
            with self.assertRaises(ValueError, msg=bad):
                UN.parse_since(bad)

    def test_the_default_is_the_newest_receipts_date_minus_one_day(self):
        text = "front matter\n\n```handoff\nsession: S469\ndate: 2026-11-30\nstatus: pending\n```\n\n" \
               "```handoff\nsession: S468\ndate: 2026-11-29\nstatus: complete\n```\n"
        self.assertEqual(UN.default_since(text), "2026-11-29T00:00:00Z")

    def test_the_default_crosses_a_month_boundary(self):
        text = "```handoff\nsession: S1\ndate: 2026-12-01\n```\n"
        self.assertEqual(UN.default_since(text), "2026-11-30T00:00:00Z")

    def test_no_receipt_means_no_default(self):
        self.assertIsNone(UN.default_since("no receipts here\ndate: 2026-11-30\n"))


class FakeFetch:
    """Stands in for `gh api`: answers by endpoint prefix, records every call, can fail on one.

    `/issues?` answers as GitHub did on 2026-12-03: the full listing is right, and the listing filtered by
    GitHub's own `since=` comes back EMPTY, though threads in it had been updated inside the window."""

    def __init__(self, fail_on=None, listing=None, timelines=None):
        self.calls = []
        self.fail_on = fail_on
        self.edit_calls = []
        self.listing = THREADS if listing is None else listing
        self.timelines = TIMELINES if timelines is None else timelines

    def edits(self, repo, numbers):
        self.edit_calls.append((repo, sorted(numbers)))
        if self.fail_on == "graphql":
            raise UN.ReadError("gh api graphql: exit 1: HTTP 502")
        return {96: [{"time": "2026-11-29T00:04:56Z", "actor": ME}]}

    def __call__(self, endpoint, paged=True):
        self.calls.append(endpoint)
        if self.fail_on and self.fail_on in endpoint:
            raise UN.ReadError("gh api %s: exit 1: HTTP 502" % endpoint)
        if endpoint == "user":
            return {"login": ME}
        if "/issues/comments" in endpoint:
            return COMMENTS
        if "/pulls/comments" in endpoint:
            return []
        if "/timeline" in endpoint:
            n = int(endpoint.split("/issues/")[1].split("/")[0])
            return self.timelines.get(n, [])
        if "/issues?" in endpoint:
            return [] if "since=" in endpoint else self.listing
        raise AssertionError("unexpected endpoint " + endpoint)


class TestMain(unittest.TestCase):
    def run_main(self, argv, fetch=None, receipts="```handoff\nsession: S9\ndate: 2026-11-27\n```\n"):
        out = io.StringIO()
        fetch = fetch or FakeFetch()
        code = UN.main(argv, fetch=fetch, edits=fetch.edits, git_name=GIT_NAME, receipts_text=receipts,
                       now="2026-11-30T21:00:00Z", stdout=out)
        return code, out.getvalue(), fetch

    def test_a_good_read_exits_zero_and_lists_his_replies(self):
        code, out, _ = self.run_main(["--since", "2026-11-26"])
        self.assertEqual(code, 0)
        self.assertIn("2026-11-26T20:19:21Z", out)
        self.assertIn("window: given as --since", out)

    def test_the_operator_is_read_from_gh_unless_named(self):
        _, _, fetch = self.run_main(["--since", "2026-11-26"])
        self.assertIn("user", fetch.calls)
        _, _, fetch = self.run_main(["--since", "2026-11-26", "--me", ME])
        self.assertNotIn("user", fetch.calls)

    def test_every_source_is_read_for_every_updated_thread(self):
        _, _, fetch = self.run_main(["--since", "2026-11-26", "--me", ME])
        joined = " ".join(fetch.calls)
        self.assertIn("/issues?state=all&per_page=100", joined)
        self.assertIn("/issues/comments?since=2026-11-26T00:00:00Z", joined)
        self.assertIn("/pulls/comments?since=2026-11-26T00:00:00Z", joined)
        for n in (100, 95, 93, 96, 104):
            self.assertIn("/issues/%d/timeline" % n, joined)
        self.assertEqual(fetch.edit_calls, [(REPO_NAME, [93, 95, 96, 100, 104])])

    def test_with_no_since_the_default_comes_from_the_newest_receipt(self):
        code, out, _ = self.run_main(["--me", ME])
        self.assertEqual(code, 0)
        self.assertIn("2026-11-26T00:00:00Z", out)  # 2026-11-27 minus one day
        self.assertIn("window: newest receipt date 2026-11-27 minus one day", out)

    def test_with_no_since_and_no_receipt_it_refuses_rather_than_guess(self):
        code, out, fetch = self.run_main(["--me", ME], receipts="no receipts")
        self.assertEqual(code, 2)
        self.assertEqual(fetch.calls, [])

    def test_a_bad_since_exits_two_before_any_read(self):
        code, _, fetch = self.run_main(["--since", "yesterday", "--me", ME])
        self.assertEqual(code, 2)
        self.assertEqual(fetch.calls, [])

    def test_a_failed_read_exits_three_names_the_call_and_never_says_all_clear(self):
        for failing in ("/issues?state=all", "/issues/comments", "/pulls/comments", "/timeline", "graphql"):
            code, out, _ = self.run_main(["--since", "2027-01-01", "--me", ME], fetch=FakeFetch(failing))
            self.assertEqual(code, 3, failing)
            self.assertIn("READ FAILED", out, failing)
            self.assertIn("HTTP 502", out, failing)
            self.assertNotIn("nothing by anyone but you", out, failing)

    def test_a_failed_login_read_also_exits_three(self):
        code, out, _ = self.run_main(["--since", "2026-11-26"], fetch=FakeFetch("user"))
        self.assertEqual(code, 3)
        self.assertIn("READ FAILED", out)


class TestWhichThreadsAreRead(unittest.TestCase):
    """2026-12-03: GitHub's `issues?since=` listing omitted three pull requests updated about four hours
    before, so the tool read 0 threads, no timeline and no description edit, and still reported no event by
    anyone else. The threads are chosen here, from the full listing, on each thread's own fields."""

    OPEN_QUIET = thread(97, created="2026-10-24T23:08:36Z", updated="2026-10-24T23:08:36Z", user=MAINT)
    OPEN_MOVED = thread(99, pr=True, created="2026-10-30T10:00:00Z", updated="2026-12-03T03:50:12Z")
    SHUT_MOVED = thread(98, pr=True, state="closed", created="2026-10-26T10:00:00Z",
                        updated="2026-12-03T05:00:00Z", closed="2026-12-03T05:00:00Z")
    SHUT_QUIET = thread(92, pr=True, state="closed", created="2026-10-01T10:00:00Z",
                        updated="2026-10-24T20:00:00Z", closed="2026-10-24T20:00:00Z")
    LISTING = [OPEN_QUIET, OPEN_MOVED, SHUT_MOVED, SHUT_QUIET]
    LINES = {97: [tl("cross-referenced", "2026-12-03T04:00:00Z", MAINT)],
             99: [tl("head_ref_force_pushed", "2026-12-03T03:00:00Z", MAINT)],
             98: [tl("merged", "2026-12-03T05:00:00Z", MAINT), tl("closed", "2026-12-03T05:00:00Z", MAINT)],
             92: []}

    def run_main(self, since="2026-12-03T00:00:00Z", listing=None):
        out = io.StringIO()
        fetch = FakeFetch(listing=self.LISTING if listing is None else listing, timelines=self.LINES)
        code = UN.main(["--since", since, "--me", ME], fetch=fetch, edits=fetch.edits, git_name=GIT_NAME,
                       receipts_text="", now="2026-12-03T08:00:00Z", stdout=out)
        return code, out.getvalue(), fetch

    def timelines_read(self, fetch):
        return sorted(int(c.split("/issues/")[1].split("/")[0]) for c in fetch.calls if "/timeline" in c)

    def listed_line(self, out, number, event):
        return [l for l in out.splitlines() if ("#%d " % number) in l and event in l and "***" in l]

    def test_a_merge_the_filtered_listing_would_hide_is_listed(self):
        code, out, _ = self.run_main()
        self.assertEqual(code, 0)
        self.assertEqual(len(self.listed_line(out, 98, "merged")), 1, out)
        self.assertEqual(len(self.listed_line(out, 99, "head_ref_force_pushed")), 1, out)
        self.assertNotIn("nothing by anyone but you", out)

    def test_the_thread_listing_is_never_filtered_by_github(self):
        _, _, fetch = self.run_main()
        listings = [c for c in fetch.calls if "/issues?" in c]
        self.assertEqual(listings, ["repos/%s/issues?state=all&per_page=100" % REPO_NAME])

    def test_every_open_thread_is_read_whatever_its_update_date(self):
        # A cross-reference does not move a thread's updated_at, so a quiet open thread is read too.
        _, out, fetch = self.run_main()
        self.assertIn(97, self.timelines_read(fetch))
        self.assertEqual(len(self.listed_line(out, 97, "cross-referenced")), 1, out)

    def test_a_closed_thread_is_read_only_when_updated_in_the_window(self):
        _, _, fetch = self.run_main()
        self.assertEqual(self.timelines_read(fetch), [97, 98, 99])
        self.assertEqual(fetch.edit_calls, [(REPO_NAME, [97, 98, 99])])

    def test_a_closed_thread_updated_exactly_at_the_boundary_is_read(self):
        _, _, fetch = self.run_main(since="2026-12-03T05:00:00Z")
        self.assertIn(98, self.timelines_read(fetch))
        _, _, fetch = self.run_main(since="2026-12-03T05:00:01Z")
        self.assertNotIn(98, self.timelines_read(fetch))

    def test_an_offset_timestamp_is_compared_as_utc(self):
        # 2026-12-02T23:30:00-06:00 is 2026-12-03T05:30:00Z: inside the window, though its text sorts below.
        t = thread(98, pr=True, state="closed", created="2026-10-26T10:00:00Z",
                   updated="2026-12-02T23:30:00-06:00")
        _, _, fetch = self.run_main(listing=[t])
        self.assertEqual(self.timelines_read(fetch), [98])

    def test_the_read_line_gives_the_threads_read_out_of_those_listed(self):
        _, out, _ = self.run_main()
        line = [l for l in out.splitlines() if l.startswith("  read: ")][0]
        self.assertIn("read: 3 threads of 4 listed", line)
        self.assertIn("3 timelines", line)

    def test_a_listing_with_nothing_to_read_says_how_many_it_listed(self):
        code, out, fetch = self.run_main(listing=[self.SHUT_QUIET])
        self.assertEqual(code, 0)
        self.assertEqual(self.timelines_read(fetch), [])
        self.assertEqual(fetch.edit_calls, [])
        self.assertIn("read: 0 threads of 1 listed", out)


class TestTheCommandLine(unittest.TestCase):
    def test_help_exits_zero_without_reading_anything(self):
        import subprocess
        r = subprocess.run([sys.executable, "-B", str(TOOL), "--help"], capture_output=True, text=True,
                           cwd=str(REPO), timeout=30)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("--since", r.stdout)


if __name__ == "__main__":
    unittest.main()
