; ----------------------------------------------------------------------------
; witness - what a man can tell of a place and a time from his own episodes: who was there, what
; someone was doing, and what he saw done. Each answer is read off the episodes the place index
; finds, the man's own links deciding which acts are the top of their chains (W1 ruling 10).
; ----------------------------------------------------------------------------

; ?belief is an act - a task or an action - rather than a state.
(define-func is-act (?belief)
  (is-a ?belief.label act))

; ?act is the top of its chain as the man holds it: no act of its actor's is among its causes - the
; drink, not the grasp the drink explains.
(define-func top-act (?act)
  (and (unsubstantial (caused-by ?act {?act.subject ? ? ? /task /ever}))
       (unsubstantial (caused-by ?act {?act.subject ? ? ? /action /ever}))))

; The deeds the man holds that the description ?acts asks, each the top of its chain: what shows
; on his face is no deed he recounts.
(define-func top-acts (?acts)
  (every ?acts (where (and (is-act @o) (top-act @o) (not (has-flag @o expressive))))))

; The acts the man holds that the description ?seen asks, done by anyone but himself, each the top of
; its chain.
(define-func acts-seen (?seen)
  (every ?seen (where (and (is-object @o.subject) (!= @o.subject @self) (is-act @o) (top-act @o)
                            (not (has-flag @o expressive))))))

; What ?who was doing during ?when, as the man holds it.
(define-func doing-during (?who ?when)
  (top-acts <doing ?who ?when>))

; "When did you leave?" - when the journey he began next after what he was at during ?when began.
(define-func when-left (?who ?when)
  (reckoned-time (next-act ?who ?when <leaving ?who>)))

; "What did you do next?"
(define-func what-next (?who ?when)
  (next-act ?who ?when @nothing))

; What the man holds done at ?where during ?when by anyone but himself.
(define-func what-was-seen (?where ?when)
  (acts-seen <seen-at ?where ?when>))

; The act ?who did next, as the man holds it, after the one he was at during ?when - the latest begun
; there at the top of its chain (next-after). @unknown when he holds no act then, or none after it.
(define-func next-act (?who ?when ?next)
  (next-after ?who (highest /start <doing ?who ?when (where (and (is-act @o) (top-act @o)))>) ?next))

; When the act ?act left off: its end, or its start while it goes on.
(define-func left-off (?act)
  (flip (eq (end-time ?act) @ongoing) (start-time ?act) (end-time ?act)))

; The earliest other act of ?who's at the top of its chain begun once ?previous left off and within
; k-next-act-seconds of it, one the description ?next describes unless ?next is @nothing.
(define-func next-after (?who ?previous ?next)
  (lowest /start <doing ?who (interval (left-off ?previous) (+ (left-off ?previous) (seconds k-next-act-seconds s)))
                   (where (and (is-act @o) (top-act @o) (>= (start-time @o) (left-off ?previous)) (!= @o ?previous)
                               (or (nothing ?next) (matches @o ?next))))>))

; TELLING - what he saw done, as a line of beats (W1 rulings 15-20), in the order they began, at
; most k-told-beats. A line that tells what was going on is said progressive (/(verb-aspect
; progressive)), one beat for each run of one act - the same actor doing the same thing to the same
; kind of thing - and a run of k-kept-times or more said as what kept going on (/(verb-aspect
; iterative): "kept drinking claret"). A line that tells what happened is told blow by blow: one beat for each stretch
; of a run whose acts follow one another, its count said (/(times n): "drank claret twice"), and a
; stretch of a run told before, something else between, said again (/again). Each beat is a line
; of its own, hedged by its own riders: told when a line told it him (/(told <the line>)), else as
; sure as he is of it; and "as she often does" when he holds a habit of its run (/(habitual
; <times>), a merged memory). @unknown when he holds no act to tell.

; The kind of thing ?thing is: @nothing for a spot, which is no thing, or ?thing itself when it is no thing he
; holds.
(define-func thing-kind (?thing)
  (cond (case (is-object ?thing) (kind ?thing))
        (case (is-spot ?thing) @nothing)
        (else ?thing)))

; ?act and ?other are of one run: the same actor doing the same thing to the same kind of thing.
(define-func same-run (?act ?other)
  (and (eq ?act.subject ?other.subject)
       (eq ?act.label ?other.label)
       (eq (thing-kind ?act.target) (thing-kind ?other.target))))

; ?act began before ?other, a start he never saw coming last.
(define-func began-before (?act ?other)
  (bind (start-time ?act) ?began)
  (bind (start-time ?other) ?other-began)
  (cond (case (unknown ?began) @false)
        (case (unknown ?other-began) @true)
        (else (< ?began ?other-began))))

; ?act began first of its run among ?acts.
(define-func run-first (?act ?acts)
  (bind @true ?first)
  (for-each ?other ?acts
    (if (and (same-run ?act ?other) (began-before ?other ?act))
        (then (bind @false ?first) (break))))
  ?first)

; How many acts of ?act's run are among ?acts.
(define-func run-count (?act ?acts)
  (bind 0 ?count)
  (for-each ?other ?acts
    (if (same-run ?act ?other) (then (bind (+ ?count 1) ?count))))
  ?count)

; The act of ?acts that began last before ?act (?later @false), or first after it (?later @true);
; @nothing when none did.
(define-func act-beside (?act ?acts ?later)
  (bind @nothing ?beside)
  (for-each ?other ?acts
    (bind (cond (case ?later (began-before ?act ?other)) (else (began-before ?other ?act))) ?side)
    (bind (cond (case (unsubstantial ?beside) @true)
                (case ?later (began-before ?other ?beside))
                (else (began-before ?beside ?other)))
          ?nearer)
    (if (and (neq ?other ?act) ?side ?nearer)
        (then (bind ?other ?beside))))
  ?beside)

; ?act begins a stretch of its run among ?acts: the act before it is of another run, or there is none.
(define-func stretch-first (?act ?acts)
  (bind (act-beside ?act ?acts @false) ?before)
  (cond (case (unsubstantial ?before) @true)
        (else (not (same-run ?act ?before)))))

; How many acts of ?act's run follow one another from ?act, nothing else between, ?act among them.
(define-func stretch-count (?act ?acts)
  (bind 1 ?count)
  (bind ?act ?at)
  (repeat (count ?acts)
    (bind (act-beside ?at ?acts @true) ?at)
    (if (cond (case (unsubstantial ?at) @true) (else (not (same-run ?act ?at))))
        (then (break)))
    (bind (+ ?count 1) ?count))
  ?count)

; ?act begins a beat of the telling: what was going on, the first of its run; what happened, the
; first of a stretch.
(define-func beat-first (?act ?acts ?progressive)
  (flip ?progressive (run-first ?act ?acts) (stretch-first ?act ?acts)))

; How many acts that begin beats, at the instant ?act began, come before ?act in ?acts.
(define-func tie-index (?act ?acts ?progressive)
  (bind 0 ?index)
  (for-each ?other ?acts
    (cond (case (eq ?other ?act) (break))
          (case (and (eq (start-time ?other) (start-time ?act)) (beat-first ?other ?acts ?progressive))
                (bind (+ ?index 1) ?index))))
  ?index)

; ?act is told after the ?beats told so far, the last of them begun at ?after, the ?ties-th of
; those begun then.
(define-func told-later (?act ?acts ?progressive ?after ?ties ?beats)
  (bind (start-time ?act) ?began)
  (cond (case (= ?beats 0) @true)
        (case (eq ?began ?after) (>= (tie-index ?act ?acts ?progressive) ?ties))
        (case (unknown ?after) @false)
        (case (unknown ?began) @true)
        (else (> ?began ?after))))

; The line a man told @self ?belief in, or @nothing when he saw it himself.
(define-func told-line (?belief)
  (bind @nothing ?line)
  (for-each ?source (sources ?belief)
    (if (and (is-belief ?source) (eq ?source.label SAY))
        (then (bind ?source ?line) (break))))
  ?line)

; The beat ?said that tells ?act, hedged: told - by ?asker himself, @you, or by another - else as sure
; as @self is of it.
(define-func hedged (?said ?act ?asker)
  (bind (told-line ?act) ?told)
  (cond (case (not (is-belief ?told)) (answer-as-sure ?said (belief-certainty ?act)))
        (case (eq ?told.subject ?asker) (set-msg-rider ?said /(told ?told @you)))
        (else (set-msg-rider ?said /(told ?told)))))

; How many acts of ?act's run @self holds in his habit of it - the most a merged memory of it stands
; for - or 1 when he holds no habit of it.
(define-func habit-times (?act)
  (bind 1 ?most)
  (bind ?act.label ?label)
  (for-each ?habit (every <ever-held ?act.subject ?label ? (where (same-run ?act @o))>:@o)
    (bind (times ?habit) ?times)
    (if (> ?times ?most) (then (bind ?times ?most))))
  ?most)

; The beat ?said that tells ?act among ?acts, said as its telling counts it: a run said as what kept
; going on, a stretch with its count, a stretch of a run told before said again, and as he often does
; when he holds a habit of its run.
(define-func counted (?said ?act ?acts ?progressive)
  (bind ?said ?beat)
  (bind (cond (case ?progressive (run-count ?act ?acts)) (else (stretch-count ?act ?acts))) ?run)
  (if (and ?progressive (>= ?run k-kept-times)) (then (bind (set-msg-rider ?beat /(verb-aspect iterative)) ?beat)))
  (if (and (not ?progressive) (> ?run 1)) (then (bind (set-msg-rider ?beat /(times ?run)) ?beat)))
  (if (and (not ?progressive) (not (run-first ?act ?acts))) (then (bind (set-msg-rider ?beat /(again @true)) ?beat)))
  (bind (habit-times ?act) ?habit)
  (if (> ?habit 1) (then (bind (set-msg-rider ?beat /(habitual ?habit)) ?beat)))
  ?beat)

; The telling of ?acts to ?asker, a line riding ?riders: what was going on when they say so
; (/(verb-aspect progressive)), else what happened. Its beats are the first of each run, in the order they
; began, the next each time the earliest not yet told. A beat of what happened says when it began,
; unless it would say the clock the beat before it said (ruling 18). When ?asker himself told him
; every one of them, he has nothing of his own to tell: "Only what you told me: that ..". @nothing when
; there is nothing to tell.
(define-func acts-teller (?acts ?riders ?asker)
  (acts-teller-up-to ?acts ?riders ?asker k-told-beats))

; (going-on-through ?act ?acts) - another of ?acts began while ?act was going on: in an account it is
; the setting the later beat befell in, said as what was going on ("I was coming up Bond Street").
(define-func going-on-through (?act ?acts)
  (bind @false ?got)
  (for-each ?other ?acts
    (if (and (neq ?other ?act) (> (start-time ?other) (start-time ?act))
             (< (start-time ?other) (end-time ?act)))
        (then (bind @true ?got) (break))))
  ?got)

; (acts-teller-up-to ?acts ?riders ?asker ?most) - acts-teller telling at most ?most beats.
(define-func acts-teller-up-to (?acts ?riders ?asker ?most)
  (bind (msg /utterable /reply ?riders) ?told)
  (bind (eq (msg-rider ?told /verb-aspect) progressive) ?progressive)
  (bind (eq (msg-rider ?told /telling) account) ?account)
  (bind (formulaic /reply only-told-response) ?only)
  (bind @nothing ?after)
  (bind 0 ?ties)
  (bind 0 ?beats)
  (bind 0 ?theirs)
  (bind @nothing ?last-when)
  (repeat ?most
    (bind @nothing ?next)
    (for-each ?act ?acts
      (if (and (beat-first ?act ?acts ?progressive)
               (told-later ?act ?acts ?progressive ?after ?ties ?beats)
               (cond (case (unsubstantial ?next) @true) (else (began-before ?act ?next))))
          (then (bind ?act ?next))))
    (if (unsubstantial ?next) (then (break)))
    (bind (recalled-when /start ?next) ?when)
    (bind (recalled-when /start /told ?next) ?told-when)
    (bind (and (not ?progressive) (not ?account) (not (unknown ?when)) (neq ?told-when ?last-when)) ?timed)
    (bind (flip ?timed (msg ?when ?next) (msg ?next)) ?said)
    (if (and ?account (going-on-through ?next ?acts))
        (then (bind (set-msg-rider ?said /(verb-aspect progressive)) ?said)))
    (bind ?told-when ?last-when)
    (bind (flip ?account (account-beat ?next ?said) ?said) ?beat)
    (bind (add-func-arg ?told (counted (hedged ?beat ?next ?asker) ?next ?acts ?progressive)) ?told)
    (bind (add-func-arg ?only ?next) ?only)
    (bind (told-line ?next) ?line)
    (if (and (is-belief ?line) (eq ?line.subject ?asker)) (then (bind (+ ?theirs 1) ?theirs)))
    (bind (+ ?beats 1) ?beats)
    (bind (flip (eq (start-time ?next) ?after) (+ ?ties 1) 1) ?ties)
    (bind (start-time ?next) ?after))
  (bind (flip (= ?theirs ?beats) ?only ?told) ?said)
  (cond (case (= ?beats 0) @nothing)
        (case ?progressive (set-msg-rider (set-msg-rider ?said /(verb-aspect progressive)) /(telling list)))
        (case ?account (set-msg-rider ?said /(telling account)))
        (else (set-msg-rider ?said /(telling chain)))))

; The beat an account of what happened tells ?act in, ?said its beat as told so far: what @self saw
; another do is said as his seeing it (seen-beat), and a walk of his own made to do something with
; what it was for (purposed-beat).
(define-func account-beat (?act ?said)
  (bind (and (neq ?act.subject @self) (saw-it ?act)) ?seen)
  (bind (and (eq ?act.subject @self) (eq ?act.label go-to)) ?own-walk)
  (bind (cond (case ?own-walk (walk-purpose ?act)) (else @fail)) ?purpose)
  (bind (cond (case (and (eq ?act.subject @self) (eq ?act.label DISCOVER)) (scene-of ?act.target))
              (else []))
        ?scene)
  (cond (case ?seen (seen-beat ?said ?act))
        (case (is-belief ?purpose) (purposed-beat ?said ?act ?purpose))
        (case (not (empty ?scene)) (scene-beat ?said ?act ?scene))
        (else ?said)))

; What @self took in of ?found when he came upon it: the happenings he holds of it that are no acts - he
; lies in a pool of blood, a pickaxe is stuck in him.
(define-func scene-of (?found)
  (bind [] ?scene)
  (for-each ?held (concat (every {?found (flag-labels happening) ? /ever})
                          (every {? (flag-labels happening) ?found /ever}))
    (if (not (is-act ?held)) (then (bind (concat ?scene ?held) ?scene))))
  ?scene)

; The beat ?said of the find ?act told with ?scene, what he took in of what he found: "and found Walter
; Pike, in a pool of blood, pickaxe in his back".
(define-func scene-beat (?said ?act ?scene)
  (bind (as-content-relation ?act) ?found)
  (bind (formulaic with-scene ?found) ?with)
  (for-each ?state ?scene
    (bind (add-func-arg ?with (as-content-relation ?state)) ?with))
  (msg ?with))

; (walk-purpose ?walk) - the act @self's walk ?walk was made for: the act among its causes, else the
; nearest task up them, past the intents and duties between - his walk up to a man to tell him a crime
; was made to report it. @fail for none.
(define-func walk-purpose (?walk)
  (bind (caused-by ?walk {@self ? ? ? /ever}) ?wp-cause)
  (cond (case (and (is-belief ?wp-cause) (is-act ?wp-cause)) ?wp-cause)
        (else (caused-by ?walk {@self ? ? ? /task /ever} /recurse))))

; The beat ?said of @self's walk ?act told with the act ?purpose it was made for: "I was coming up Bond
; Street to light Cooper's Passage" - a man going somewhere in order to do something says so.
(define-func purposed-beat (?said ?act ?purpose)
  (bind (as-content-relation ?act) ?walk)
  (bind (as-content-relation ?purpose) ?for)
  (bind (msg (formulaic in-order-to ?walk ?for)) ?beat)
  (flip (eq (msg-rider ?said /verb-aspect) progressive) (set-msg-rider ?beat /(verb-aspect progressive)) ?beat))

; @self saw ?act with his own eyes: one of its sources is his sight.
(define-func saw-it (?act)
  (bind @false ?saw)
  (for-each ?source (sources ?act)
    (if (eq (sense ?source) observed) (then (bind @true ?saw) (break))))
  ?saw)

; How far off @self was when he saw ?act - near, distant or far - from where his eyes took it in to
; where it was; unsure when he cannot say.
(define-func sight-band (?act)
  (bind (distance (perceived-from ?act) (place-of ?act)) ?metres)
  (cond (case (unsubstantial ?metres) unsure)
        (case (<= ?metres k-near-sight-m) near)
        (case (<= ?metres k-far-sight-m) distant)
        (else far)))

; The beat ?said of ?act, said as @self saw another do it, and how far off he was: /(seen <band>).
(define-func seen-beat (?said ?act)
  (set-msg-rider ?said /(seen (sight-band ?act))))

; What he saw done at ?where during ?when by anyone but himself, the acts ?seen describes, told to ?asker
; as what was going on, else that he was not there (or-absent).
(define-func seen-teller (?asker ?seen ?where ?when)
  (or-absent (acts-teller (acts-seen ?seen) (/(verb-aspect progressive)) ?asker) ?where ?when))

; "What did you see there then?"
(define-func what-seen (?asker ?where ?when)
  (seen-teller ?asker <seen-at ?where ?when> ?where ?when))

; The telling ?told of what he saw at ?where during ?when, else the three honest answers of a man who
; saw nothing: he was there and saw nothing (@nothing), he was somewhere else then ("I wasn't there"),
; or he holds nothing of where he was (@unknown).
(define-func or-absent (?told ?where ?when)
  (cond (case (substantial ?told) ?told)
        (case (substantial (any <at @self ?where ?when>)) @nothing)
        (case (substantial (any <whereabouts @self ?when>)) (formulaic wasnt-there-response))
        (else @unknown)))

; What ?who was doing or did during ?when, his acts ?doing describes at the top of their chains, told
; to ?asker as ?riders say.
(define-func doing-teller (?asker ?riders ?who ?when ?doing)
  (or-idle (acts-teller (top-acts ?doing) ?riders ?asker) ?who ?when))

; "What was he doing then?", told as what was going on (/(verb-aspect progressive)), or "what did he do
; then?", told as what happened ([]).
(define-func what-done (?asker ?who ?when ?riders)
  (doing-teller ?asker ?riders ?who ?when <doing ?who ?when>))

; The telling ?told of what ?who was doing during ?when, else, when he holds no act of ?who then but
; was where he saw him, that ?who did not seem to be doing much (ruling 4); else what ?who is wont
; to do then (or-habit).
(define-func or-idle (?told ?who ?when)
  (cond (case (substantial ?told) ?told)
        (case (substantial (any <doing ?who ?when (where (saw-it @o))>)) (formulaic idle-response ?who))
        (else (or-habit ?who ?when))))

; Where ?who was during ?when, the place ?whereabouts describes, else what ?who is wont to do then
; (or-habit).
(define-func place-teller (?who ?when ?whereabouts)
  (bind (highest /start ?whereabouts) ?where)
  (cond (case (unsubstantial ?where) (or-habit ?who ?when))
        (else ?where)))

; "Where was he then?" - the place of the latest episode of his begun then.
(define-func where-was (?who ?when)
  (place-teller ?who ?when <whereabouts ?who ?when>))

; "Was he in Kilkenny on Sunday?" - whether the man holds an episode of ?who's during ?when at the place
; ?where means to him or at one he knows within it.
(define-func was-at (?who ?where ?when ?asker)
  (prob <at ?who (held-place ?where ?asker) ?when>))

; The place ?where means to the man: the one he holds, a place said by its address resolved held-only as
; ?asker said it; @fail when he holds none it can mean.
(define-func held-place (?where ?asker)
  (cond (case (is-object ?where) ?where)
        (case (is-address ?where) (named-held ?where ?asker))
        (else @fail)))

; The part of the day ?band of the day the event ?event describes began, past midnight for the night.
(define-func band-of (?event ?band)
  (band-interval (start-time (any /most-substantial ?event)) ?band))

; "Where were you the night he died?"
(define-func where-was-band-of (?who ?event ?band)
  (where-was ?who (band-of ?event ?band)))

; "When did it begin?" (Marcus 2026-12-21, Merlin docs/plans/natlang_chart_grammar_plan.md): of ?episodes, the
; episodes the question is about - (every D) of a description, (involving ?seen /per) of a sighting - the first the
; talk with ?asker told, reckoned from memory; when it told none, or ?last asks the last time, the last of them, said
; "the last time was .." when there were several or the last is asked; that he does not know, for none.
(define-func when-began (?episodes ?asker ?last)
  (began-reply (first-told-of ?episodes ?asker) ?episodes ?last))

; when-began's answer: the time of ?told, the first of ?episodes the talk told, unless ?last asks the last time;
; else the last of them.
(define-func began-reply (?told ?episodes ?last)
  (cond (case (and (not ?last) (is-belief ?told)) (reckoned-time ?told))
        (else (last-time-reply (latest-of ?episodes) (or ?last (> (count ?episodes) 1))))))

; The episode begun first, of his beliefs the lines of his talk with ?asker say, that is among ?episodes; @nothing when
; no line says one.
(define-func first-told-of (?episodes ?asker)
  (bind (shared-talk ?asker) ?talk)
  (bind @nothing ?first)
  (if (substantial ?talk)
      (then (for-each ?line (bb-public-read-keys ?talk bbk-line)
              (for-each ?one (said-beliefs ?line.target)
                (if (and (among ?one ?episodes) (or (nothing ?first) (< (start-time ?one) (start-time ?first))))
                    (then (bind ?one ?first)))))))
  ?first)

; Whether ?am-one is in the list ?am-list.
(define-func among (?am-one ?am-list)
  (bind @false ?am-found)
  (for-each ?am-each ?am-list
    (if (eq ?am-each ?am-one) (then (bind @true ?am-found) (break))))
  ?am-found)

; The episode of the list ?lo-list begun last; @nothing for none.
(define-func latest-of (?lo-list)
  (bind @nothing ?lo-latest)
  (for-each ?lo-one ?lo-list
    (if (or (nothing ?lo-latest) (> (start-time ?lo-one) (start-time ?lo-latest)))
        (then (bind ?lo-one ?lo-latest))))
  ?lo-latest)

; when-began's answer of ?episode when the talk told none of its episodes: when it began, reckoned; "The last time
; was at eight" when ?said-last; that he does not know, when he holds none or no longer knows when it began.
(define-func last-time-reply (?episode ?said-last)
  (bind (flip (is-belief ?episode) (recalled-when /start ?episode) @unknown) ?when)
  (cond (case (not (is-belief ?episode)) (msg /utterable /reply @unknown))
        (case (not ?said-last) (reckoned-time ?episode))
        (case (unknown ?when) (msg /utterable /reply @unknown))
        (else (msg /utterable /reply (formulaic last-time ?when)))))

; "When did that happen?" - the first beat of the line ?that, the last in the talk that asserted something, reckoned
; from his memory of it.
(define-func when-that (?that)
  (reckoned-time (said-episode ?that)))

; His memory of the first thing the line ?that, the last in the talk that asserted something, says: the first of his
; beliefs it says (said-beliefs) - of a telling, its first beat ("I was coming up Bond Street to light Cooper's
; Passage"); @nothing when it says none of his. More than one expression, so a question's unwinding keeps its call
; and the line is read by the man asked, never by the player's parse.
(define-func said-episode (?that)
  (bind (flip (is-belief ?that) (said-beliefs ?that.target) []) ?said)
  (cond (case (> (count ?said) 0) (nth 0 ?said))
        (else @nothing)))

; HABIT (W1 C3) - when nothing he holds of that time answers: the places ?who frequents in the
; parts of the day ?when reaches into, the habit tally's {?who frequent <building> <part of the
; day>}, at most k-told-habits. He does not know - or, placing himself somewhere else then, he
; was not there - but she is in the Red Lion most evenings. @unknown when no habit answers either.
(define-func or-habit (?who ?when)
  (bind (every <frequents ?who ? ? (where (part-during @o.auxiliary ?when))>:@o) ?habits)
  (bind (highest /start <whereabouts @self ?when>) ?mine)
  (bind (substantial ?mine) ?elsewhere)
  (for-each ?habit ?habits
    (if (and ?elsewhere (spatial ?mine building ?habit.target))
        (then (bind @false ?elsewhere))))
  (bind (flip ?elsewhere wasnt-there-habit-response dont-know-habit-response) ?opener)
  (bind (formulaic /reply ?opener) ?said)
  (bind 0 ?told)
  (for-each ?habit ?habits
    (if (< ?told k-told-habits)
        (then (bind (add-func-arg ?said ?habit) ?said)
              (bind (+ ?told 1) ?told))))
  (flip (= ?told 0) @unknown ?said))

; How @self knows what ?that states, the line "that" means in his talk with ?asker, asked who told
; him (?asked who) or how he knows (how): a line another said is that man's telling - "You did, just
; now", "Silas Brennan told me"; a line of his own, who told him the first of its beats he was told -
; or nobody did, he saw it himself. @unknown when ?that is no line.
(define-func source-teller (?asker ?asked ?that)
  (bind (shared-talk ?asker) ?talk)
  (bind (and (is-belief ?that) (eq ?that.subject @self)) ?own)
  (bind (flip (and (is-belief ?that) (not ?own)) ?that @nothing) ?source)
  (if ?own
      (then
        (for-each ?beat (msg-sentences /whole ?that.target)
          (bind (beat-source-line ?beat) ?told)
          (if (is-belief ?told)
              (then (bind ?told ?source) (break))))))
  (if (and ?own (matches ?that.target (formulaic only-told-response ?..)))
      (then (for-each ?told (beliefs-saying (nth k-formulaic-payload-field ?that.target))
              (bind (told-line ?told) ?source)
              (if (is-belief ?source) (then (break))))))
  (cond (case (and (is-belief ?source) (eq ?source.subject ?asker)) (told-by-you ?source ?talk ?asked))
        (case (is-belief ?source) (formulaic told-by-response ?asked ?source.subject))
        (case ?own (formulaic saw-it-response ?asked))
        (else @unknown)))

; ?asker told it him, said as the answer ?asked asks it: "You did" / "You told me", and "just now"
; when the line ?line was said in ?talk.
(define-func told-by-you (?line ?talk ?asked)
  (flip (eq (said-in ?line) ?talk)
        (formulaic told-by-you-response ?asked just-now)
        (formulaic told-by-you-response ?asked)))

; The line that told @self the beat ?beat, or @nothing when he saw it: its /(told <line> ..) rider.
(define-func beat-source-line (?beat)
  (bind (msg-rider ?beat /told) ?told)
  (flip (is-list ?told) (head ?told) ?told))


; The most beats a witness's telling holds: the runs of acts he names in one line.
(define-const k-told-beats 4)

; The most habits a witness gives in one line when nothing he saw answers.
(define-const k-told-habits 2)

; How long after an act a witness looks for what he did next: what he did after it is begun within it.
(define-const k-next-act-seconds 43200.0)

; How many acts of one run a witness tells as what kept going on, not what was going on: two
; glasses are "she was drinking claret", three "she kept drinking claret".
(define-const k-kept-times 3)

(define-const k-what-happened-margin-minutes 10)

; How far off a man sees another do something, as he would say it: within a few paces near, a street's
; length off at a distance, beyond that far off.
(define-const k-near-sight-m 15.0)
(define-const k-far-sight-m 150.0)

; (what-happened ?asker ?when) - "what happened?": the account @self gives of the matter at hand, ?when
; (the talk's then), from k-what-happened-margin-minutes before it to as long after: his own acts and
; those he saw others do, only the happenings (acts flagged happening: crimes, movement, strong
; physical acts), told to ?asker in the order they began, every one of them - what is too fine for
; the account is left out by the flag, never by a count.
(define-func what-happened (?asker ?when)
  (happened-teller ?asker <happenings (around ?when k-what-happened-margin-minutes)>))

; (around ?when ?minutes) - the interval ?when spans, widened by ?minutes on either side; ?when itself
; when it is no interval (the @then of a talk about no time yet), so the question waits on what is meant.
(define-func around (?when ?minutes)
  (cond (case (is-interval ?when)
          (interval (- (start-time ?when) (seconds ?minutes min)) (+ (end-time ?when) (seconds ?minutes min))))
        (else ?when)))

; (happened-teller ?asker ?happenings) - the happenings ?happenings describes, told to ?asker in the
; order they began, as his account (/(telling account)): ordered by its beats, no clock said. A
; happening done for another is told too, with what it was for (account-beat): a walk with its purpose,
; the step that ended it as where he came to. What he did to talk with ?asker, or to come and tell him,
; is the telling, not the account: his walk up to ?asker is told last, as one beat with what it was for
; - "Then I came to see you, to report the crime" - and nothing he did once he set out on it is.
(define-func happened-teller (?asker ?happenings)
  (bind (shared-talk ?asker) ?ht-talk)
  (bind (walk-up ?asker ?happenings) ?ht-walk)
  (bind (every ?happenings
               (where (and (is-act @o) (not (has-flag @o expressive))
                           (unsubstantial (caused-by @o {@self attend-talk ?ht-talk /ever} /recurse))
                           (unsubstantial (caused-by @o {@self intent {@self SAY ? ?asker} /ever} /recurse))
                           (or (unsubstantial ?ht-walk) (began-before @o ?ht-walk)))))
        ?acts)
  (bind (acts-teller-up-to ?acts (/(telling account)) ?asker (count ?acts)) ?told)
  (bind (mourned ?acts) ?ht-dead)
  (bind (cond (case (unsubstantial ?ht-dead) ?told)
              (else (add-func-arg ?told (msg (formulaic god-rest ?ht-dead)))))
        ?ht-told)
  (bind (came-to-tell ?ht-walk) ?ht-came)
  (bind (cond (case (or (unsubstantial ?ht-told) (unsubstantial ?ht-came)) ?ht-told)
              (else (add-func-arg ?ht-told ?ht-came)))
        ?ht-told)
  (cond (case (or (unsubstantial ?told) (eq ?ht-told ?told)) ?told)
        (else (set-msg-rider ?ht-told /(telling account)))))

; (walk-up ?asker ?happenings) - @self's walk up to ?asker among ?happenings, made for an act of his - to
; tell him something; @nothing when he made none.
(define-func walk-up (?asker ?happenings)
  (bind @nothing ?wu-walk)
  (for-each ?walk (every ?happenings (where (and (eq @o.subject @self) (eq @o.label go-to) (is-object @o.target) (eq @o.target ?asker))))
    (if (is-belief (walk-purpose ?walk)) (then (bind ?walk ?wu-walk) (break))))
  ?wu-walk)

; (came-to-tell ?walk) - the beat that tells @self's walk ?walk up to a man, with the act it was for: "Then I
; came to see you, to report the crime"; @nothing for no walk.
(define-func came-to-tell (?walk)
  (cond (case (unsubstantial ?walk) @nothing)
        (else (bind (as-content-relation ?walk) ?ctt-went)
              (bind (as-content-relation (walk-purpose ?walk)) ?ctt-done)
              (bind (formulaic in-order-to ?ctt-went ?ctt-done) ?ctt-came)
              (msg (formulaic then ?ctt-came)))))

; The man @self tells of finding dead among ?acts whom he held dear, his death said with a blessing; @nothing
; when he found none.
(define-func mourned (?acts)
  (bind @nothing ?dear)
  (for-each ?act ?acts
    (bind ?act.target ?found)
    (if (and (eq ?act.subject @self) (eq ?act.label DISCOVER)
             (substantial (any {?found condition dead /ever}))
             (substantial (any {@self like|adore|love|cherish|admire|revere ?found /ever})))
        (then (bind ?found ?dear) (break))))
  ?dear)

; (who-was-around ?asker ?where ?when ?else) - "who was there?" of the matter at hand: every man he holds at
; ?where from k-what-happened-margin-minutes before ?when to as long after, besides ?asker and himself -
; told by what he holds each living man doing there, in the order it began: a man he knows only
; by sight is told by what he saw him do. Men he holds no act of are named. "Who else" (?else) leaves out
; the men the talk with ?asker has named already; when it leaves out every one, he says there was nobody
; else, and who there was: "Nobody. The only people I saw were Walter and the man."
(define-func who-was-around (?asker ?where ?when ?else)
  (around-teller ?asker <who-there ?where (around ?when k-what-happened-margin-minutes) ?asker>
                 (around ?when k-what-happened-margin-minutes) ?else))

; (around-teller ?asker ?men ?window ?else) - who-was-around's telling.
(define-func around-teller (?asker ?men ?window ?else)
  (bind (flip ?else (bb-read-keys (shared-talk ?asker) bbk-mention) []) ?at-named)
  (bind [] ?at-all)
  (bind [] ?at-men)
  (bind [] ?at-acts)
  (for-each ?man (every ?men)
    (bind (and (neq ?man @self) (neq ?man ?asker)) ?at-other)
    (if ?at-other (then (bind (concat ?at-all [?man]) ?at-all)))
    (if (and ?at-other (not (in-list ?at-named ?man))
             (unsubstantial (any {?man condition dead /(during ?window)})))
        (then (bind (concat ?at-men [?man]) ?at-men)
              (bind (concat ?at-acts (top-acts <doing ?man ?window>)) ?at-acts))))
  (cond (case (not (empty ?at-acts)) (acts-teller-up-to ?at-acts [] ?asker (count ?at-acts)))
        (case (not (empty ?at-men)) ?at-men)
        (case (and ?else (not (empty ?at-all))) (formulaic none-else ?at-all))
        (else @nothing)))

; (looks-teller ?asker ?asked) - "Can you describe him?": how the man ?asked means to @self looks, as he
; holds it - each fact a description of his looks tells (describing-label .. looks), said of when he saw
; him. A look made in poor light is told with the light, what he made out of it sure and what he took
; less sure apart: "The light was dim, but I could make out that he was tall. And it looked like he was
; limping." @unknown when he holds nothing of how the man looks.
(define-func looks-teller (?asker ?asked)
  (bind (asked-man ?asked ?asker) ?lt-man)
  (bind [] ?lt-sure)
  (bind [] ?lt-unsure)
  (if (is-object ?lt-man)
      (then
        (for-each ?fact (every {?lt-man ? ? ? /ever /prob?})
          (if (describing-label ?fact.label looks)
              (then
                (if (eq (belief-certainty ?fact) @true)
                    (then (bind (concat ?lt-sure [?fact]) ?lt-sure))
                    (else (bind (concat ?lt-unsure [?fact]) ?lt-unsure))))))))
  (bind (sighting-light ?lt-man) ?lt-light)
  (bind (and (substantial ?lt-light) (neq ?lt-light lit)) ?lt-poor)
  (bind (looks-said (looks-seen ?lt-man ?lt-sure)) ?lt-made-out)
  (bind (looks-said (looks-seen ?lt-man ?lt-unsure)) ?lt-looked)
  (bind (not (empty ?lt-sure)) ?lt-some-sure)
  (bind (not (empty ?lt-unsure)) ?lt-some-unsure)
  (cond (case (and (not ?lt-some-sure) (not ?lt-some-unsure)) @unknown)
        (case (and ?lt-poor ?lt-some-sure ?lt-some-unsure) (formulaic made-out ?lt-light ?lt-made-out ?lt-looked))
        (case (and ?lt-poor ?lt-some-sure) (formulaic made-out ?lt-light ?lt-made-out))
        (case (not ?lt-some-sure) (formulaic looked-like ?lt-looked))
        (case (not ?lt-some-unsure) (looks-told ?lt-man ?lt-sure []))
        (else (looks-told ?lt-man ?lt-sure [(formulaic looked-like ?lt-looked)]))))

; (looks-told ?man ?looks ?after) - the beliefs ?looks of how ?man looks that @self volunteers, told as
; an account a look a sentence (looks-seen), then the sentences ?after.
(define-func looks-told (?man ?looks ?after)
  (bind (concat (looks-seen ?man (volunteered ?man ?looks (speaker-voice))) ?after) ?lt-told)
  (set-msg-rider (with-sentences (msg /utterable /reply) ?lt-told) /(telling account)))

; (looks-seen ?man ?looks) - each belief of ?looks of how ?man looks, said of when he was seen.
(define-func looks-seen (?man ?looks)
  (bind [] ?ls-said)
  (for-each ?look ?looks
    (bind ?look.label ?ls-label)
    (bind ?look.target ?ls-look)
    (bind (concat ?ls-said [(quote {?man /past ?ls-label ?ls-look})]) ?ls-said))
  ?ls-said)

; (looks-said ?looks) - the facts of a man's looks ?looks said as one: the fact alone, else all of them.
(define-func looks-said (?looks)
  (flip (= (count ?looks) 1) (head ?looks) ?looks))

; (sighting-light ?man) - how lit @self held the space he saw ?man do something in, at the darkest; @nothing
; when he holds no light of any.
(define-func sighting-light (?man)
  (bind @nothing ?sl-light)
  (for-each ?seen (every <ever-held ?man ? ?>:@o)
    (if (and (is-act ?seen) (saw-it ?seen))
        (then
          (bind (any /most-substantial {(place-of ?seen) light-level ?}) ?sl-held)
          (if (is-belief ?sl-held)
              (then
                (cond (case (eq ?sl-held.target unlit) (bind unlit ?sl-light))
                      (case (neq ?sl-light unlit) (bind ?sl-held.target ?sl-light))))))))
  ?sl-light)
