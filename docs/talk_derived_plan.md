# Talk as a derived state - prototype plan

Being in a talk is a state, not an act. Nothing prices it, nothing competes for it, and losing any
competition ends nothing. Only the acts within a talk compete: its lines, and the attending that
keeps a man's body with the others. What a task holds against other acts is what it is doing now,
and the conditions it declares must hold while it runs - never everything it might ever reach.

The acceptance criteria are the talk robustness plan's (Merlin docs/plans/talk_robustness_plan.md):
user acts of one conversation share it; no utilities, however balanced, produce a pathological talk;
construction first, resilience second; less surface, never more rules.

Tags: [verified] = seen in code or a run's output while writing this plan; [inferred] = everything
else, a case's recorded mechanism included when it was not traced here.

## 1. The talk

A TALK BEGINS when a hail is answered. The hail and the take-up write each man's part: the answerer
as he takes the hail up, the hailer once it is taken up.

A MAN IS IN A TALK until one of these holds:
- he is left alone in it;
- he sees no other participant he believes awake: out of sight is out of the talk;
- he has said his leave-taking in it.

While a hail stands in the talk it is not over: its hailer is coming into it.
One think, talk-over, clears his part on any of the three. No act holds the part.

ONLY LINES COMPETE for the talk. Every hail, response, refusal, line and goodbye is a SAY on the
mouth, priced by its own intent. A line to a participant out of earshot waits; presented, attending
walks him back within talk distance of the man he means to speak to (what-focus).

A MAN ANSWERS WITH HIS MOUTH. The take-up and the refusals are one verbal act. He refuses only when
something keener holds his mouth, he is weary of company, or he despises the hailer. The take-up
holds only the mouth once the footprint (section 2) is built: today a task runs on the union of
every motor its rules reach through the intents it maintains (mc_rule_analysis.cc, the task motor
union) [verified], so the take-up reaches the legs through the say driver's walk-up and loses to an
errand on them [verified: Felicie Hacquoil's take-up, want 483, lost to her running find-thing,
obligation 500, January 18 06:00].

GOODBYE. When the talk is talked out, the take-leave driver holds an intent to say his leave-taking
to the talk, at both levels of detail. Saying it to its end ends his part. A participant whose hail
obliges him - an officer of the law, his master, his mother or father - is his to dismiss: he keeps
from his goodbye until that man has been quiet in the talk for k-obliger-wait-minutes (5), counted
from that man's last line in the talk's log, or from his joining it when he has said none.

ATTENDING. take-talk-spot is the bodily part of a talk: within talk distance of whom he talks to,
facing him, seated when a seat is free. Every reason to stay proposes it at its own price - the talk
itself while something is left to say, each participant whose hail obliges him, and any purpose that
wants the talk held (a hiring, a proposal of marriage, vows) from its driver. Outbid, his body goes
to what outbid it; he stays in the talk while he still sees the others. Under constraints (section
3) attending is the talk's constraint, within talk distance of the focus, and take-talk-spot is the
act that restores it.

Only drivers propose attending, never a line's intent. An act with a task among its utility parents
is not weighed against acts outside that task (action_pipeline.h, displaces: under_a_task)
[verified], and a line's intent stands under the task that wants the line said. Attending proposed
from it drops out of competition whenever that task runs and comes back when it stops: an errand
beats the task while attending is exempt, attending beats the errand once the task is gone, and the
task restarts - for ever [verified: Estelle Ahier, 1440 restarts of get-acquainted and set-mealtimes
in a January week].

AN UNANSWERED HAIL is a turn-down in the hailer's mind: a hail that fails without an answer leaves
the same memory a refusal does, and he waits for the man to hail him back. It spaces a hail that can
never be answered (a man hailing his dead wife) to once a day; it does not stop it.

## 2. The footprint

What a task competes on is what it is doing:
- A RUNNING task competes on the motors of the acts proposed or running under it now. The bartending
  task holds his legs while a serving under it walks, and nothing between servings.
- A FRESH proposal competes on what it would perform: its motor union, without any act proposed
  /preparatory on the way there (the say driver's walk-up, hail and take-up are). A fresh take-up is
  the mouth; a fresh flirt the mouth and whatever its own rungs propose.
- A preparation that runs counts once it runs: a walk-up under a catch-up adds the legs to the
  catch-up's footprint while it walks, and is weighed against errands then.
- A node merged under several parents counts in each parent's footprint.
- Unchanged: the loser of a selection is demoted to its proposal; exclusive acts always compete;
  hosting is scoped to an object; an uninterruptable line keeps its motors; the per-motor selection
  of actions is untouched.

Selection reads node motor masks in about a dozen places (action_pipeline.h) [verified]; only those
that weigh tasks against tasks read the footprint, and each is read before it is changed. A running
task whose footprint grows owes a selection: an action proposed under it must set
task_selection_owed, which only task proposals do today (motivating_network_ops.h) [verified for
task proposals; actions not checked].

## 3. Constraints

A running task may declare a CONSTRAINT: a condition on the man that must keep holding while it
runs, priced at the task's utility. Selection weighs any act whose effect would break it against
that task; an act that leaves it intact does not compete with it, whatever motors it uses. A motor is
one kind of constraint: nothing else moves these legs.

  (constraint (within ?wp))                      ; work: he stays within his workplace
  (constraint (within-talk-distance ?focus))     ; attending: he stays where his partner hears him
  (constraint (can-reach ?stack))                ; take-my-letters: the stack stays within reach

Spatial constraints come first; a constraint on time is not part of this design.

THE REGION. A spatial constraint names an entity on the one containment chain - a room, a unit, a
building, a park, a town - and that entity's kind is its granularity: the venue of an activity is
whatever its venue is, the back parlour or the whole church. Nothing else says how wide it is. Only
a task holds a constraint; a role in an activity binds a man through the task its driver proposes
(section 4).

THE TEST. An act breaks (within ?region) when the place it takes him to does not lie inside
?region: ?region is neither that place nor on that place's containment chain. Inside is all that
counts, never overlap: held within the parlour, a walk to the church that holds it breaks it; held
within the church, a walk to its vestry keeps it. Only where the act ends is tested, never the way
there. The chain is read in his own mind; a place whose chain he does not know breaks every place
constraint.

AN ACT'S PLACE. Only an act that moves him has one, so an act that does not move never meets a
spatial constraint. A mover carries it in its own pattern (go-to's ?dest, WALK's ?dest) and is
weighed on it as proposed. A task that moves him declares its place from its own arguments,
(takes-to ?wp), bound as it is proposed; a task that reaches a mover and declares none breaks every
place constraint. Once the task runs, its live go-to is weighed on its own destination.

A TASK'S OWN ACTS NEVER BREAK ITS CONSTRAINT. Parent and child never compete
(for_each_competing_task, displaces, transition_rival), and a constraint is weighed through the
same competition, so a task's descendants are exempt from it: a serving's trip to the cellar across
the yard is the job's own and breaks nothing of the job's. The serving still breaks attending's
constraint, since attending is not its ancestor.

A BROKEN CONSTRAINT IS RESTORED by the task's own act: attending's walk back to the focus, the walk
back to the post. A constraint that holds proposes nothing, so two men who both hold within talk
distance of each other are both satisfied when either arrives.

A CONSTRAINT IS A STATE, ONE TERM: in a talk is the talk's constraint holding (in sight of the
others), so what keeps him in the talk and what ends it are the same condition.

WHAT IT REPLACES [inferred until built]:
- category / hosts / scope: within this object is a constraint;
- the post-stay DWELLs of work-task.mc, and the DWELL read-mail runs beside take-my-letters to keep
  the stack within reach;
- the co-located gate on wed's vow rung.
One talk at a time is not a constraint: two talks' distances can hold at once, so it stays the
talk's exclusivity (section 4).

THE BARTENDER. The girl sits at the end of the counter by the wall; he serves customers on the far
side. Bartending holds within the pub; between servings it holds nothing else, so attending - within
talk distance of her - has his legs. A serving's walk breaks that distance, is weighed against
attending at the job's price and wins: he goes. The serving ends, attending restores the distance,
and he walks back to her. His lines to her run on his mouth throughout. The billiard hall breaks
within the pub and loses to the job.

THE LESSONS THE DESIGN KEEPS:
- A loser is demoted to its proposal. Leaving outbid tasks running cost the town about five times
  the deliberation and shuttled efforts across the legs (Merlin 80d72545b, measured by 2cddc00fa)
  [inferred, commit text]; constraints narrow who competes, never what losing means.
- Hosting stays scoped to an object: unscoped exemption sets let a tell end a wedding as a whole
  task (80d72545b) [inferred, commit text].
- No rule compares, reads back or predicts a bid (utility_out_of_rules_plan.md): a constraint is
  declared and the engine weighs it.

## 4. Activities

An ACTIVITY is a shared thing several men take part in together: a mental object with a roster of
roles, each role with the acts it offers, the constraint it binds its holder by and the norms it is
judged by; a way in and a way out; and its state - its stage, whether it is over - derived from its
record, never stored. Time and place are anchors a kind may have, not parts of every activity: a
night out moves from pub to pub, a talk is wherever its men are, a carter's work has hours and no
venue.

THE KINDS. Activity is the general kind; each kind beneath it declares its own identity anchors, as
meal already overrides occasion's (concepts.mon) [verified]:

| Kind | Identity | Roles | Where its roles are bound | Over when |
|---|---|---|---|---|
| talk | its participants | participant | near the others | goodbye, or out of sight |
| meal | venue, held-on | cook, diner | the home | the meal is eaten |
| occasion: wedding, birthday party, dinner party | host, held-on | host, couple or celebrated, guest, officiant | the venue's premises | its stage, or its hours |
| shift | employer, held-on | barman, clerk, potman | the workplace, a beat, or nowhere | its hours |
| night out | whoever proposed it, the evening | companion | near the others | fewer than two remain |
| game: whist, billiards, dominoes | its players | player, dealer | the table | the hand or rubber ends, or its players leave |
| match: cricket, rugby | the sides, the date | player, captain, umpire, spectator | the pitch; the stands | play ends |

Occasion stays the kind for a planned event known by invitation, where {host, held-on} is what
identifies it; a talk or a night out is not forced to have a host.

THE WORD. Activity means the shared thing and nothing else. The ontology's game is one already: "a
group activity object" with its participants under activity-state (concepts.mon) [verified the
declarations, the comment inferred]. The object an act's (scope ..) names, held on its node as
activity_obj, is the activity the act happens within (motivating_network_ops.h,
motivating_belief_data.h) [verified]. The engine's other use of the word - an act with no task among
its utility parents (under_a_task) - is renamed a pursuit.

ROLES BIND THROUGH THEIR TASKS. What binds a man is his role, not the activity: at a match the
players are bound to the pitch and the spectators to the stands; at a wedding the couple to the venue
until the vows and a guest until it is over. A role binds him only through the task its driver
proposes - attend, wed, work, attending - and that task's constraint; a role declares no constraint
of its own, so there is one way a man is bound. A role is bound to a place (the wedding, the shift,
the party) or to its people (the talk, the night out, a walk together).

WHAT IT IS FOR. No pathology of the talk robustness plan (F1 to F11) needs activities. They are the
ontology's shape and words for what the talk, the occasions, the meals, the games and the shift
already are; a part of them is built only where it deletes more corpus than it adds.

WAYS IN. One activity, or a standing membership, admits a man to another: a household to its meals,
a congregation to the service, an employment to the shift, an invitation to the occasion, an
agreement in a talk to the night out, the night out to its card game. The job is the membership and
outlives every shift; it is not an activity.

STARTED WITHIN. An activity records once, when it begins, the activity it was started within, and
never changes it: a talk two wedding guests begin at the wedding is started within the wedding, and
a talk is started within an activity when the hailer and the man hailed both take part in it as the
hail is made. Each man records it as the talk comes into his mind - the hailer as his hail is made,
the man hailed as he hears it - by what he takes part in and where he sees the other ({<talk>
occasion <occasion>}, note-talk-within), so it lives in each mind as that mind's own objects. Two
top-tasks whose activities share a root - followed up the started-within links (/activity-parent,
started-within) - do not compete; any other two compete by utility as usual, so news from outside
can outbid the wedding and everything begun within it. A talk begun outside that walks into the
wedding stays outside, and an outsider joining a talk begun within it leaves it there. Endings are
the activity's own: each ends by its own record, the started-within link plays no part in them -
a man who leaves the card table for the bar is still on the night out; one who goes home breaks both
and leaves each by its own rule. One of a kind at a time - one talk, one card game - stays the kind's
exclusivity (exclusive_act_label) [verified], judged on the activity itself, not its root.

Nothing of this section is built; constraints (section 3) come first.

## 5. Open points

5.1 Does a task's constraint bind its own preparation? The groom's wed holds within the venue; the
vow's SAY prepares by going to find the bride. That go-to descends from wed through the SAY intent
wed maintains, so under the parent/child exemption it breaks nothing of wed's. The groom cases
(section 6) say no exception: G6 needs his own preparation free to leave the venue (the ring left
at home), and G5 is wed's own rung (the vow intent held only while she is co-located), not selection.

5.2 Does breaking a constraint run the loser's exit act first? An errand that wins against attending
breaks the talk's constraint; if the talk's exit - his goodbye - runs first, he says it before he
walks off, and a man in a talk who hails another man leaves his talk by it. If not, he walks off
without a word and the hail from inside a talk stays a waiting precondition. Neither needs an engine
rule: the hail's (out-of-talk) precondition has no achieve (funcs/preconditions.mc) [verified], and
given one - the intent to say his leave-taking - a man who would hail another leaves his talk by its
goodbye first, through the precondition machinery that exists; an errand that draws him away still
leaves without a word, which no pathology (F1 to F11) names.

5.3 Is a constraint a (running-requirements ..) that selection also weighs? The declaration exists:
what must hold to start and go on holding while the task runs, with an achieve standing in while it
does not (parsing/mc_task.h) [inferred from its comment; the runtime not read], used by go-drink,
attend-church-service, go-to-bed, rest, read-at and go-to [verified]. Its achieve is the restore.
Then wed and attend are proposed from their lead time, not all day (both gate on held-today today
[verified]), so the groom does not walk to the venue at dawn (G1).

5.4 Does a place constraint bind the premises around the venue - its building or unit and its
grounds - rather than the venue entity? A party in the pub's back room must let a guest fetch a drink
at the bar (B5), and a party at home must let the children into the garden (B4). The enclosure
label already reads the building or unit holding a place (spatials.mon) [verified the declaration],
so the premises need no new spatial read; how a garden is placed on the containment chain is not
checked.

5.5 Must a task that moves him declare its place, with an undeclared mover breaking every place
constraint? go-drink takes no arguments [verified]; undeclared, it would win promotion over a
waiting groom and then stand running on a walk that never wins (G3). If 5.3 holds, the running
requirement is the declaration: go-drink's (stands-in-room-of [k bar-room] [k pub-building]) says
where it takes him, a pub no venue holds, and no (takes-to ..) is added.

5.6 Is the shift an occasion hosted by the employer? An occasion's host is a human
(states.mon: (.state host (.tar [k human] @object))) [verified]; the shift needs an org to host it,
so an absence slights the employer as a missed party slights its host.

## 6. Acceptance cases

F the footprint, C constraints, A activities, D the derived talk (built), N none of them. A verdict
is a prediction [inferred] until the step that carries it is gated.

The groom at his wedding
| Case | What he does | Verdict |
|---|---|---|
| G1 the morning, the vows at eleven | breakfasts and dresses, then sets out | C, with wed proposed from its lead (5.3) |
| G2 at the church, the bride not there yet | waits, talks with the guests | C |
| G3 a friend asks him for a drink | declines | C, with (takes-to ..) (5.5) |
| G4 the bride in the vestry | goes in to her | C |
| G5 the bride late, not in the church | waits; never goes to fetch her | N: wed's own rung |
| G6 the ring left at home | goes for it, or sends the best man | C, his own preparation exempt (5.1) |
| G7 the privy outside, the need urgent | goes and comes back | C |
| G8 hailed from the street | answers, does not leave the church | C |
| G9 the vows exchanged | stays for the reception | A: the guest's role binds him, not wed |
| G10 jilted | waits, then gives up | N: wed's belief-timeout |
| G11 a shift on the wedding day | the wedding | C: two constraints, settled by price |

A night out with friends
| Case | What happens | Verdict |
|---|---|---|
| N1 "meet at the Crown at eight" | each goes there for eight | A: whoever proposed it hosts |
| N2 two men in a talk say "let's go now" | they walk there together, still talking | A: bound to the people |
| N3 "let's try the Bell instead" | all move on | A: bound to the people, not the Crown |
| N4 the privy in the yard | goes and comes back | C |
| N5 supper at home | leaves, with a word | C, and 5.2 |
| N6 his round | buys for all | A: the round is a turn, like the talk's floor |
| N7 a talk with a stranger at the bar | still on the night out | A: siblings |
| N8 the others drift home | it ends when fewer than two remain | A: over by its roster |

A birthday party
| Case | What happens | Verdict |
|---|---|---|
| B1 a mother hosts her son's party | she hosts, he is celebrated | A: roles beyond the host |
| B2 the guests' gifts, the host's toast | acts aimed at another role | A |
| B3 a surprise party | he knows nothing until he walks in | A: no role, so no constraint; only those invited or holding a role read its board |
| B4 a party at home, children in the garden | they play there | C, with the premises (5.4) |
| B5 a party in the pub's back room, a guest goes to the bar | fetches his drink | C, with the premises (5.4) |
| B6 the host runs out for more beer | goes | C, his own preparation exempt |
| B7 two parties the same evening | one, then perhaps the other | C: settled by price |
| B8 it ends | at its hours | A: over by its hours |

Weddings
| Case | Recorded mechanism | Verdict |
|---|---|---|
| W1 groom loops between the venue and searching for his bride | wed's vow rung against its own SAY's preparation; patched by the co-located gate | N: the gate stays (5.1) |
| W2 wedding at home, the two in different rooms all day | nobody went to the other's room | N |
| W3 read-mail queued behind a wedding called a man out of every talk | top_outbidding_task | F, C |
| W4 a household couple never wed | the bride's failed hail kept its sync claim on both, deadlocking the vow's hail | C if a sync is a constraint of the running hail, else N |
| W5 the vow SAY never comes | wed rung holds, no SAY | N |
| W6 a fiancee meets a disguised man as a second object | identity | N |
| W7 every groom married by hearing the bride's vow | pre-bound roles | N |
| W8 a tell ended wed and attend as whole tasks | whole-task competition | F |
| W9 the bride does not cook | unstable cook election | N |

Marriage proposals
| Case | Recorded mechanism | Verdict |
|---|---|---|
| P1 propose-marriage outbid its own talk, a 119-hail loop | no category: the task competed with its own talk's presence | F |
| P2 Gaspard's talk with Olivia ends the instant he is engaged | the presence's price came from the proposal line; read-mail outbid it | D |
| P3 propose-marriage idle five days | a stale belief that the bride is asleep | N |
| P4 Gaspard's proposal stalls a day | Felicie turns his hail down for her mail hunt [verified] | F |

Mail hunting
| Case | Recorded mechanism | Verdict |
|---|---|---|
| M1 wives turn husbands down for find-thing, about 26 a week | the take-up carries the legs [verified for Felicie] | F |
| M2 husbands hold a part with no presence | the presence lost on the legs to the errand | D |
| M3 Ferdinand Goudie and Hortense Hacquoil ping-pong | presence lost to find-thing, which lost to find-out in the same selection | F, C for the talk; the outbid-by-loser half is a selection rule apart |
| M4 read-mail runs a DWELL beside take-my-letters | a concurrent walk broke STACK-TAKE's reach | C |
| M5 Gideon Bree turned down | take-up tied with read-mail's errand, the tie to the running task | F |

Talking
| Case | Recorded mechanism | Verdict |
|---|---|---|
| T1 the bartender | the job owns the legs; the post-stay DWELL [verified] | C |
| T2 a part with no way out | the presence that must win | D |
| T3 hailing from inside a talk | no clean way to leave one talk for another | C, if 5.2 is yes |
| T4 two talks at once; a SAY and a hail begin in one step | exclusive group judged late | C for one talk at a time; the step timing N |
| T5 Edmond Guille re-hails Henrietta Walker while she gives birth | GIVE-BIRTH holds every motor, the mouth too | N: the turn-down memory spaces it |
| T6 a man hails his dead wife | the say driver hails a man he knows dead [verified] | N: a gate on the hail |
| T7 catch-up lost its asking once outbid | the union put errands against it | F |
| T8 Mary goes to bed in a talk | the presence held the part | D |
| T9 John Howard walks 180 times in 10 minutes, both men placing | each walks toward the other | C |
| T10 talk-cheap and stay-idle stress degenerate | the presence oscillates [verified on main] | D |

## 7. Later: answering from where his tasks take him

He answers a hail from what he knows of where his running tasks take him, never from their prices:
- (a) one leads him far - another building: he declines and says why;
- (b) one keeps him moving about the house: he takes it up - "yes, but you'll have to keep up with
  me" - and the hailer follows him;
- (c) he stays close: an ordinary take-up.
An obliging hail - an officer's, a master's, a parent's - is never declined. The place an act happens
in is the same notion constraints read (section 3). Open: what keeps a followed talk alive at a
doorway, where the follower is a stride out of sight.

## 8. Known gaps

- Goodbye before walking off: until 5.2, a man an errand draws away leaves without a word.
- Hailing from inside a talk: the hail's (out-of-talk) is a waiting precondition; until 5.2 a man in
  a talk who wants to hail a man in sight waits until his talk is talked out.
- The player: his roster writes are hand-written by the host funcs; walked off without his goodbye,
  he stays on the board alone.
- A turn-down memory lasts k-turned-down-seconds (a day) or until the man hails him back.
- wed rung 9 (wed-into-home) tests the home belief and writes the public household board in one
  fire: the fire-atomicity check of the talk-audits branch named it on the committed corpus
  [inferred, from that session's notes]; a dropped household write would not be redone.
- classify-secret-crime casts one activation per remembered crime and aborts at the sixteenth
  (January seed 4246 on this corpus) [verified the abort; the cause inferred].

## 9. The final design (RULED 12-02, Marcus: "ok ... start implementing")

RULED 12-02 (Marcus): the parts the plan changes are designed whole, built in one go, and only the
final state is debugged; nothing is fixed in machinery the design replaces. This section replaces the
stepwise course. The requirements it answers (Marcus, the talk robustness plan):
- R1 user acts of one conversation share it, never ending and starting it as they outcompete each other;
- R2 whatever the utilities, well balanced or malformed, no pathological or prohibited talk arises;
- R3 by construction first; detection, prevention and time-outs second;
- R4 less corpus surface and engine complexity, never more rules, exceptions or special cases.

### 9.0 What this changes in the design above, and why it is better
Sections 1 to 3 stand: the derived talk, the footprint, constraints. Four things change.

1. THE ANSWER (section 1, "a man answers with his mouth"). Above: the take-up and the refusals are
   proposed together and selection picks, "he refuses only when something keener holds his mouth".
   Keener is a price comparison, so whether he answers yes is decided by bids - against R2. Measured
   12-02 in the func town: Gideon Brehault, humiliated by Eliza Walker that instant, angry at her and
   contemptuous, took her hail up because the take-up bid 698.1 against the averse refusal's 692.8;
   she rebuffed out, the test's driver hailed again, 125 hails and an abort [verified, REPL]. Now: one
   answer, chosen by ordered conditions (9.3), proposed alone. Better: the averse man cannot take her
   up under any prices (R2, by construction), and five priced rungs and six values go (R4).

2. SPACING HAILS (section 1, "an unanswered hail is a turn-down ... spaces a hail to once a day; it
   does not stop it"; and the corpus's rehail awkwardness price). Both space by time, priced or
   counted. Measured 12-02: given a way out of a talk (the goodbye achieve), men left and came straight
   back - talk-cheap aborted on a hail search past 128, seed 4243 gained 46 ping-pongs [verified,
   scoreboard s1-goodbye]. Now: no re-hail without a new reason (9.2 H2). Better: the loop needs a
   reason to come back, and the condition removes it whatever any price (R2, R3); the price and the
   memory both go (R4). Worse in one way, for ruling: a line older than the parting waits until they
   meet, where today it was retried after a day.

3. LEAVING (open point 5.2, section 8 "goodbye before walking off"). Above: "neither needs an engine
   rule ... through the precondition machinery that exists". Measured 12-02: wrong - an achieve may
   stand only a proposal in, an intent is refused [verified, rule_runtime.cc]. Now: the intent stand-in
   (a few engine lines), the excuse goodbye said by attending's closing when an act takes him away,
   the rebuffing goodbye (ruled 12-02). Better: N5 and T3 pass (he leaves with a word, he leaves a talk
   to hail another), with no rule beyond the goodbye kinds.

4. WHERE HIS TASKS TAKE HIM (section 7, "later"). Above: a later addition. Now part of the answer
   (9.3 case 5): the busy refusal is decided by the place his running task takes him, the place notion
   constraints read. Needed, because without it "busy" has no condition left but a price.

5. THE COURSE (old section 9, stepwise landings). Replaced by one build of the final state (ruled
   12-02): steps 1 to 3 rework the same rules, and fixing one step's state was work the next undid -
   the averse tests, the hail loops and take-talk-spot's churn (516 started, 469 interrupted) all sit
   in machinery 9.3 and 9.6 replace.

THE PRINCIPLE. Prices choose only among behaviours that are all legal: which line first, whether he
stays in a talk or walks off with a word. Whether he answers, how he answers, whether he may hail,
when a talk ends and what holds his body are decided by conditions, never by bids [inferred until
built: the claim each part below is gated on].

### 9.1 The talk - as built (section 1)
A talk begins when a hail is answered; a man is in it until he is alone in it, sees no other
participant awake, or has said a leave-taking in it; talk-over clears his part; no act holds it
[verified, built]. Unchanged.

### 9.2 Entering - the hail
ONE PROPOSER. The say driver is the only rule that proposes a hail, for a line he means to say to a man
he is in no talk with [verified]. Unchanged.

A HAIL IS MADE ONLY BY CONDITION, each a gate on the say driver's hail rung, none a price:
- H1 he believes the man alive and awake (T6). New, one conjunct.
- H2 NO RE-HAIL WITHOUT A NEW REASON (F1). A man he has parted from - a talk of theirs ended, or a hail
  of his turned down or unanswered - he hails again only for a line he came to mean after the parting,
  or once that man has hailed him. The line's intent is younger than the parting, or it waits until
  they meet. This one condition REPLACES the rehail awkwardness price (act-awkwardness's hail term,
  awkwardness-now, rehail-awkwardness, left-me, k-rehail-awkward-minutes, k-band-value-span's use
  there) and the day-long turn-down memory (bbk-turned-down, note-turned-down, forget-turned-down,
  turned-down-by, k-turned-down-seconds): what both approximated by time is said by the reason itself.
  owe-hail-back stays: a busy refusal owes the hailer a hail of his own, a new reason by construction.
- H3 OUT OF ANY TALK (F3): (out-of-talk) stays the hail's precondition, and its achieve is his goodbye
  (9.4): a man in a talk who means to hail another leaves his talk by a word first. This needs the
  engine to accept an intent as an achieve's stand-in (the check took only a proposal; built and
  reverted 12-02, a few lines in rule_runtime.cc). Tried alone it looped (talk-cheap abort, ping-pong
  46 on seed 4243); H2 is what closes that loop, so the two land together.

### 9.3 Answering - by reasons, else by what it is worth (F8, F9; the robustness plan's D4)
Where he has a reason, the reason decides, and answer-hail proposes that one answer at (declare-utility
unbeatable): the answer is a decision already made. In order, the first that holds:
1. he means to speak to the hailer - a line of his to him intended, or his own hail of him proposed or
   begun, or a take-up begun: TAKE IT UP (his own call taken; F8 crossing hails, F8a a man never turns
   down one he is pursuing);
2. the hailer obliges him - an officer of the law, one he answers to: TAKE IT UP;
3. he is averse to the hailer: REBUFF - the retort when he despises him or is impolite, else the curt
   refusal;
4. he has had his fill of company (company crowded): the WEARY refusal.
Else taking the hail up is a choice between talking and what he is doing, made by task selection: the
take-up is proposed at what it is worth to him (hail-utility). A hail from within an activity he takes
part in - a fellow guest's at the wedding, a hail made in his own talk - is part of it and competes with
nothing of it (section 4, started within). One from outside competes with his running top-task: winning,
he takes it up and what he was doing waits; outbid, he turns it down at once with the BUSY refusal
naming the act that outbid the take-up ("I must go now because ..."), owing the hail back
(busy-decline). The refusal is a few words over his shoulder (flags pausing), so what outbid the
take-up goes on. Outbid by a word of his own - a line, a hail, an answer - he waits and answers once
it is said.

### 9.4 Leaving - the kinds of goodbye
A leave-taking said in the talk ends his part (talk-over, one func leave-taking-line naming the kinds):
- BYE, (formulaic [] leave-taking bye): the talk talked out (take-leave driver) [verified, built];
- REBUFF, (formulaic [] rebuff-leave-taking), construed an insult: in a talk with one he is averse to,
  with nothing left to say himself (rebuff-leave driver) [built 12-02, uncommitted];
- EXCUSE, (formulaic [] leave-taking excuse ?reason) - already in the pack [verified]: said by attending's
  closing when an act that takes him away has won against it (9.6), and as the achieve of
  (out-of-talk) before a hail (9.2 H3), the reason being the act that takes him away. N5: he leaves
  supper's talk with a word.
An obliging participant is his to dismiss (take-leave's k-obliger-wait-minutes) [verified, built].

### 9.5 The footprint (section 2), engine
A running task competes on the motors of the acts proposed or running under it now; a fresh proposal
on its motor union without what it reaches as /preparatory (the walk-up, the hail, the take-up). A
take-up is the mouth. Every read of a node's motor mask in selection sorted into task-against-task
(reads the footprint) and action selection (unchanged); an act proposed under a running task owes a
task selection. Removes F9's family: M1, M5, P4, T7, W3, W8 (section 6).

### 9.6 Constraints (section 3), engine and corpus
A running task declares what must keep holding while it runs; selection weighs an act that would break
it against that task, and an act that keeps it does not compete with it. RECOMMENDED rulings for the
open points, so the design is one thing:
- 5.1 no exception: a task's own descendants never break its constraint (parent and child never
  compete) [verified the competition exemption];
- 5.3 yes: a constraint is a (running-requirements ..) that selection also weighs; its achieve is the
  restore. One declaration, which exists (go-drink, attend-church-service, go-to-bed, rest, read-at,
  go-to) [verified the users];
- 5.5 yes, through 5.3: a mover's place is its running requirement or its pattern's destination; a task
  that moves him and declares neither breaks every place constraint;
- 5.4 the premises: a place constraint on a venue holds within the building or unit that holds it
  (the enclosure label) [verified the declaration; the garden's place on the chain unchecked];
- 5.6 deferred with activities.
ATTENDING is take-talk-spot running while he is in a talk with others, its running requirement within
talk distance of the man he talks to (what-focus), its achieve the walk back. Its price is the keenest
reason to stay (stay-want, stay-obliged) [verified, built]. An act that would take him out of talk
distance is weighed against it: losing, it waits; winning, attending's closing says the EXCUSE goodbye
(9.4) and ends. Either outcome is legal (R2): he stays, or he goes with a word.
DELETED: category, hosts and scope (14, 10 and 10 rule files) [verified the counts]; the post-stay
DWELLs of work-task.mc; read-mail's DWELL beside take-my-letters; the co-located gate on wed's vow rung
(W1 stays N per 5.1: the gate is wed's own condition, kept). T1 the bartender, T9 the two placing men
(one restores, both satisfied), M4 follow.

### 9.7 Kept as built
keener_rival_of (a loser casts no vote); the event audits, inert; the scoreboard.

### 9.8 Each pathology, and what stops it
| | By construction | Second line |
|---|---|---|
| F1 re-hail loops | H2: no re-hail without a new reason | audit no-ping-pong |
| F2 a part with no way out | the derived talk: talk-over, three ways out | audit part-alone |
| F3 two talks, a hail beside a talk or line | H3 (out-of-talk) achieved by goodbye; verbal-act exclusive group | audits one-talk-each, no-hail-within-talk, one-verbal-act |
| F4 a hail that never ends | the hail's and take-up's give-up budgets | audit taken-hail-standing |
| F5 speaking to one who cannot hear | the say driver's earshot gate; attending restores distance | audit line-out-of-earshot |
| F6 a floor held | unchanged (presented turns) | audit turn-held; worked if it scores |
| F7 replies | unchanged | audit reply-twice; worked if it scores |
| F8 crossing hails, self-referential declines | 9.3 case 1: one answer, his own call taken | audits turn-down-wanted, rehail-turned-down |
| F9 an act outbids its own talk or prerequisite | footprint; a task's own acts never break its constraint | flip-flop detector |
| F10 flip-flop, fan-out | keener_rival_of; constraints narrow who competes | fan-out abort, flip-flop detector |
| F11 tests that do not test | event audits, inert; the scoreboard | |

### 9.9 Surface
Deleted: four of answer-hail's five price rungs and six funcs/consts; the say driver's take-up rung;
the awkwardness price and the turn-down memory (about 10 funcs and consts); category / hosts / scope
across 14 rule files; the post-stay DWELLs. Added: H1 and H2 (two conjuncts and one func), the answer's
order (one rule), the rebuff and excuse goodbyes (one driver, one phrase), the intent stand-in (a few
engine lines), the footprint and the weighed running requirement (engine, replacing the motor union
and category's exemption sets) [inferred until built; counted after].

### 9.10 Build and gates
One build, on the talk-derived branches rebased onto main: 9.2 to 9.6 together. Then the scoreboard
(section 10) against main; failures traced and fixed in this state only. Out of scope until then:
activities (section 4), the pursuit rename, F6 and F7 beyond what scores.

### 9.11 Ruled 12-02 as written
- 9.2 H2: a line older than the parting waits until they meet, with no day limit.
- 9.3: the answer is unbeatable, and "keener" is no reason to decline; the busy refusal is decided by
  where his running task takes him (case 5), the place notion of 9.6.
- 9.4 / 9.6: attending's closing says the excuse goodbye when outbid by an act that takes him away.
- 9.6: the recommended answers to 5.1, 5.3, 5.4, 5.5.

## 10. Gates

The scoreboard. Each step is judged against main LOJ on main Merlin's executables, and against the
step before:
- mlint;
- the func suite;
- the January week: act counters, every talk audit's hits, unsettled thinks, and the task-outbid
  counts;
- every gauntlet, both clocks, talk-life among them; a wall-clock miss on a loaded machine is re-run
  before it counts;
- restore and dialogue;
- the adversarial set: the January week on seeds 4243 to 4246, and six price perturbations of the
  talk (talk cheap, talk dear, stay in the errand band, stay in the idle band, refusals above any
  take-up, no rehail spacing).

The derived talk (section 1) passes them all but awkward-want-hail (untraced) and classify-secret-crime
on seed 4246, where main aborts seeds 4243 and 4245 on men hailing the dead and degenerates under
talk-cheap and stay-idle [verified].

## 11. Record: step 0 as built, and the step 1 trials (12-02)

Kept from the stepwise course section 9 replaces; the trials are why 9.0 changes what it changes.

STEP 0 IN DETAIL (RULED 12-02: 0.1 rebase first, 0.2 on-begin / on-end, 0.3 state audits as an
on-begin with a period, 0.4 not folded - work of a rejected design never folds in).
- ORDER (0.1): rebase first, so the engine work starts from main. LOJ main is 42 commits past the derived
  talk's base and 3 of its files moved there (social-consts, funcs/talk.mc, say-driver) [verified];
  action_pipeline.h has not moved since the audits-merlin base, so keener_rival_of applies as it is
  [verified]. Main has no macros: k-talk-settle-grace-s becomes a (define-const ..) in consts/.
- THE EVENT AUDIT, an engine piece:
  - HEAD (0.2): an event on one belief of the mind's: (on-begin {..}:?x) or (on-end {..}:?x).
    (after <seconds>) judges it that long after the event; (every <seconds>) judges an on-begin again
    at that period while the belief holds. STATE AUDITS (0.3): the state audits (one-talk-each, a part while seeing no
    other participant awake) are an on-begin of the belief the state stands on, with a period.
  - The engine judges it serially at the end of the step the event or its due instant fell in, after
    the merge. A due instant never adds a step and never sets a timer on the mind; the judgement
    waits for the first step at or after it. Nothing an audit does dirties a mind.
  - Its own event list per mind, fed from the born and ended commit sites (belief_inception.cc:356,
    committed_belief_editor.cc:298) for the labels an audit subscribes, by a relation flag of its
    own. Never the appraisal queue: that drops silently when full (mind.cc:2257), so sharing it
    would change what the reflexes see [verified].
  - Evaluated the way a reflex gate is (reflex_runtime.cc fire_reflex: the head matched against the
    one belief, binds, when, effects; one enumeration role at most): no role cache, no activation,
    no wake registration.
  - Pure by load error: belief, board and world writes and (chance ..) are refused in an audit
    (audit-purity widened); (expect ..) and (debug-print ..) are its only effects.
  - Inert is proved, not assumed: the January week with every audit against none, msim --compare,
    zero movement outside the audits' own rows. The digest cannot judge it, since audit names are
    minted strings [inferred].
  - Every audit on main is respelt onto it (12 files, most already an act's start, a few role
    heads) and the polling (audit ..) think is deleted.
- THE FOLD, from audits-merlin / audits-loj:
  - KEPT: keener_rival_of (action_pipeline.h); the 7 new audits as event audits, restated against
    the derived talk (part-without-presence becomes a part while seeing no other participant
    awake; taken-hail-standing an on-end of the hail /succ, after the settle grace, with the hailer
    off the board); the widened I1; the talk-life gauntlet, its reads of a take-up through the
    derived talk's take-up.
  - DROPPED, the one-act prototype: answer-hail-driver, say-driver rung 8, every
    maintain-talk-presence edit, answered-hail / answers-of over the presence, the gauntlets
    respelt onto the presence.
  - NOT FOLDED (0.4): atomic fire writes, the fire-atomicity load error and the stage rewind, with
    the household wed-into-home fix beside them - they repaired a hazard the one-act prototype made,
    and stay on the talk-audits branch.
  - The tool fixes (REPL show [k], mxlog multi-word text) ride along as their own commit.
- THE SCOREBOARD: one script in Merlin tests/ running every gate of section 10 against main and
  against the step before, printing one table of counts where perfect is every row at zero.
- AS BUILT (12-02, uncommitted; Merlin worktree talk-derived from 7c10f5791, LOJ talk-derived rebased
  onto 8b26070d):
  - An (audit ..) is agenda k_audit: never on the think agenda. Its head's label is flagged on the
    ontology; the born and ended commit sites note the event on the mind; t_rule_runtime::judge_audits
    judges them serially after the dirt test, in mind-id order, as fire_reflex judges a reflex, under a
    mint ban, with throwaway claim and board lanes. The judging context is observing: no func memo, no
    reader filed, and a func that writes the mind or the world or rolls is an error. A held event or
    due leaves the lists when its belief is deallocated. A belief born or ended while the audits are
    judged is an error (the tripwire). (cooldown ..), rungs and a second role are load errors on an
    audit; mlint exempts audits from the think-scheduling checks, as it does reflexes.
  - Inert, measured: the January week on the same corpus, judged against an exe that never judges -
    rule firing, acts, detectors, role caches and signatures all unchanged; only the audits' own rows
    and their funcs' work counters move [verified]. The first attempt moved 47 rule counters: (visible)
    is a look that teaches the mind where a man is, so an audit calling it made him look. An observing
    (visible) now answers from the same visibility test and learns nothing.
  - Every audit on main respelt (12 files); the new audits restated against the derived talk:
    part-alone (was part-without-presence; judged the settle grace after another's part ends), taken-hail-standing (on the take-up's end, after the settle
    grace), line-out-of-earshot, reply-twice, turn-down-wanted and rehail-turned-down, turn-held, and
    no-part-beside-hail beside no-hail-within-talk (the widened I1). Dropped: the
    out-of-shouting-distance audit - the derived talk has no such rule. unanswered-hail is judged from
    the hailer's side now, a minute into his hail.
  - Known limit: an audit with a period starts from its belief's birth, so a world restored from a .msb
    runs none of them until the belief is born again.
  - The scoreboard: Merlin tests/talk/run_scoreboard.ps1 + score.py; the suite runners gained -Apps (a
    frozen exe folder), and the gauntlet runner -All and an output folder per gauntlet.

STEP 1 - THE DERIVED TALK FINISHED (corpus only).
- awkward-want-hail traced and fixed at its cause.
- The hail's precondition that he believes the man he hails alive (T6).
- (out-of-talk) achieves his goodbye (5.2): a man who would hail another leaves his talk by it (T3).
- The couples who rejoin with rehail spacing removed traced.
- audit-part-alone's first form was wrong (12-02): it judged every minute from the start of his part,
  so it counted a man in the step his partner left, before his own talk-over had its turn. Traced:
  Estelle Ahier left Armand Fautrat's talk at 8:01 and his part ended at 8:01 too [verified, REPL]. It
  is judged now the settle grace after another's part in his talk ends. Not judged: a partner who walks
  out of sight and keeps his part - no event marks it.
- Func on the rebased corpus: averse-answer, averse-hail-answered and disguise-mask-hood never fire,
  awkward-duty-hail fails - the same on the main exe and with no audits, so the derived talk's [verified].
- TRIED AND REJECTED (12-02): (out-of-talk) achieved by the intent to say his goodbye, with an engine
  change letting a precondition's achieve stand an intent in (the check took only a proposal). Scored
  against step 0: talk-cheap aborted on a hail search past 128, seed 4243 gained 46 ping-pong hits,
  defence-jump and talk-invariants-jump began to fail, nothing improved [verified]. Both reverted. A man
  who leaves a talk by its goodbye to hail another comes round again; that loop is to be traced before
  this is tried again.
- The averse func tests (12-02, traced): the test's victim, John Howard, hails Lucienne Carre in the very
  instant the test has her humiliate him; the hail is taken and the two share a talk from then on, so
  her hail of him - the act the test judges his answer to - never comes. In the derived talk nothing
  ends a talk with one a man has just turned averse to; on main the presence, priced by his wants, would
  have lost [inferred]. Open with Marcus: does aversion end a talk (a goodbye), or does the test exclude
  a man whose hail of her is in flight.
- confess (deception step 7) fanned out past 16 activations - every guilt by every talk by every
  participant before its (when ..) asked (is-player ..) - on main too (talk-dear). The player filter moved
  into the role, its own commit, for the deception work to take or drop.
First landing: the derived talk replaces the presence on main.
