# SPEC-0040 — Scoring, streaks and difficulty

Status: Implemented — automated and owner-reported functional acceptance passed
Milestone: M9
Intent: EXP-04, EXP-02. Reward successful decisions without punishing survival or rewarding empty time.

- R1: Keep base enemy/gift/completion/remaining-HP awards. Add a transparent encounter-local streak bonus for consecutive defeats without HP loss; initial proposal first kill base only, second +25% base, third +50%, fourth and later +100% cap, integer rounding down. Shield absorption preserves streak; HP loss, encounter boundary and restart reset it. No timer spans quiet sectors; no penalty to earned points. No bonus for collision or despawn.
- R2: Core owns authoritative award breakdown and total, bounded nonnegative arithmetic and one award per actual defeat/pickup. Presentation consumes breakdown; results explain streak bonus separately. Failure gets no completion/HP bonus; terminal scores freeze. Preserve M4 linear policy for legacy configurations.
- R3: Version new scoring namespace per route; legacy records retained without mutation or comparing incompatible rules. Debug reset clears active and legacy route records only; UI distinguishes old and new records when presented. No network, accounts or leaderboard.
- R4: Authored difficulty increases through combinations of learned patterns; standard mode only in M9. Difficulty settings and meta progression deferred to M12. Tune enemy density, cue timing and gift reachability rather than inflate HP or reduce reaction time indiscriminately.

## Acceptance and tests

R1–R2: exact award sequences, rounding, cap, reset, shield, duplicate suppression, terminal freeze and overflow boundary; assert displayed total equals authoritative core ledger. R3: isolated UserDefaults fixtures verify preservation and reset, route independence, persistence/relaunch. R4: successful route fixtures plus failure/retry; device review of fairness and whether streaks motivate interesting decisions. If playtesting shows streaks hurt enjoyment, propose simplification rather than retaining a feature for its own sake.

## Validation evidence

Candidate d22e2ea2329f773b876cda1429b6b9e532d267bc: CI 46209650210 and Mobile CI 46209650217 passed. Owner reported all manual checks passed on November 28, 2026, including groups C and D. See [M9 validation record](../../implementation/M9-validation.md) for exact results and limitations. Functional acceptance recorded as reported; integration evidence metadata is tracked under SPEC-0041.
