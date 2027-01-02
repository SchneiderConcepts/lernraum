# Session transitions and ordering

Event | Origin | Destination and action
---|---|---
Launch / process restart | Any | Locked, empty authority. Never serialize or reconstruct a grant
Device challenge | Locked and foreground | Approving. Only one request, revision captured, 60 second limit
Inactive during challenge | Approving | Hold success until resumed. No profiles available
Denied, exception, cancel, timeout, hidden, paused or detached | Approving | Locked. Invalidate the revision before accepting another request. A native prompt may still complete
Positive matching response in foreground | Approving | Guardian. Load roster and stores under that grant. Storage failure locks with retry
Create or import | Guardian | Remain in roster, no learner selection
Cancel profile confirmation | Guardian | Stay in approved roster, no learner grant. Exit locks
Confirm selection or use an authorized report shortcut | Guardian | Draining. Check current roster object, capture only ID and optional destination. Close report session, remove old graph, clear focus and stop narration
Barrier completes in same revision and foreground | Draining after handoff | Learner. Reopen scoped stores, require exactly one match, build a fresh keyed navigator. Resolve any shortcut there
Press switch, guardian action from lesson or exit | Learner | Revoke, drain, locked. Fresh device approval for a different learner
Lesson pause | Learner | Learner. Existing learning timer rules apply
Inactive, hidden, paused, detached, device lock signalled by lifecycle or timeout | Guardian / learner / handoff | Invalidate synchronously, drain to locked. Repeated events supersede earlier completions
Resume after revocation | Locked | Locked, no replay
Removal | Guardian | Mark ID unavailable, serialize with profile mutations, clear current report and stores, replace roster. Clear report selection. No fallback

The absolute limits of three minutes for the roster and thirty for learning are conservative engineering defaults for adult rehearsal, pending approval. This is separate from the report idle lock. Every active grant is terminated on interruption. A future persistent lock could retain a protected resume target, but locked here carries none. B1 withdrawal and OS lock detection require a later verified implementation. No B mode can start.

## Linearization

1. Revocation increments the revision and clears the current reference before callbacks or awaits. Stale exit closures cannot terminate a later grant. Expiration checks also use a Stopwatch. The Flutter timer drives visible teardown. Coverage of OS sleep and task snapshots requires hardware.
2. AppController serializes profile actions and observation/reward work in two queues. Checkpoints serializes whole-file updates. The last authority check immediately precedes dispatch of rename, or encrypted append under the existing journal lock. An already dispatched OS operation may finish after revocation, on its original ID only. Revocation can leave a staging file. No rollback or secure purge is claimed.
3. SessionAccess.drained waits on the composition disposal future. AppController.drain awaits the profile tail, observation tail and both workspace queues. It waits for settlement, not proof of success. Pending work that has lost authority is refused. No new grant before settlement. An interrupted handoff cannot issue a grant even if its old barrier later finishes.
4. Deletion comes after the learner barrier. The current report rewrite, workspace removals and final roster replacement are separate commits. A crash or loss of authority between commits can require reconciliation. A failed operation is not evidence of erasure. No cross-process transaction or archival deletion was added.
5. The root cancels the speech owner and invalidates scheduled playback. Replacing the widget graph disposes session timers, route state, dialogs and semantics. Switching out of learning disposes the model client. Assistance already sent and OS accessibility echoes cannot be recalled. Secondary OS challenges such as vault setup can cause focus loss and conservative denial on some platforms. Verify on hardware, do not relax revocation based on presumed dialog origin.
