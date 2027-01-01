; ----------------------------------------------------------------------------
; witness - what a man can tell of a place and a time from his own episodes: who was there, what
; someone was doing, and what he saw done. Each answer is read off the episodes the place index
; finds, the man's own links deciding which acts are the top of their chains (W1 ruling 10).
; ----------------------------------------------------------------------------

; ?belief is an act - a task or an action - rather than a state.
(define-func (is-act ?belief)
  (is-a ?belief.label act))

; ?act is the top of its chain as the man holds it: no act of its actor's is among its causes - the
; drink, not the grasp the drink explains.
(define-func (top-act ?act)
  (unsubstantial (caused-by ?act {?act.subject ? ? ? /act /ever})))

; The deeds the man holds that the description ?acts asks, each the top of its chain: what shows
; on his face is no deed he recounts.
(define-func (top-acts ?acts)
  (every ?acts (where (and (is-act @o) (top-act @o) (not (has-flag @o expressive))))))

; The acts the man holds that the description ?seen asks, done by anyone but himself, each the top of
; its chain.
(define-func (acts-seen ?seen)
  (every ?seen (where (and (is-object @o.subject) (!= @o.subject @self) (is-act @o) (top-act @o)
                            (not (has-flag @o expressive))))))

; What ?who was doing during ?when, as the man holds it.
(define-func (doing-during ?who ?when)
  (top-acts <doing ?who ?when>))

; "When did you leave?" - when the journey he began next after what he was at during ?when began.
(define-func (when-left ?who ?when)
  (reckoned-time (next-act ?who ?when <leaving ?who>)))

; "What did you do next?"
(define-func (what-next ?who ?when)
  (next-act ?who ?when @nothing))

; What the man holds done at ?where during ?when by anyone but himself.
(define-func (what-was-seen ?where ?when)
  (acts-seen <seen-at ?where ?when>))

; The act ?who did next, as the man holds it, after the one he was at during ?when - the latest begun
; there at the top of its chain (next-after). @unknown when he holds no act then, or none after it.
(define-func (next-act ?who ?when ?next)
  (next-after ?who (highest /start <doing ?who ?when (where (and (is-act @o) (top-act @o)))>) ?next))

; When the act ?act left off: its end, or its start while it goes on.
(define-func (left-off ?act)
  (flip (eq (end-time ?act) @ongoing) (start-time ?act) (end-time ?act)))

; The earliest other act of ?who's at the top of its chain begun once ?previous left off and within
; k-next-act-seconds of it, one the description ?next describes unless ?next is @nothing.
(define-func (next-after ?who ?previous ?next)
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
(define-func (thing-kind ?thing)
  (cond (case (is-object ?thing) (kind ?thing))
        (case (is-spot ?thing) @nothing)
        (else ?thing)))

; ?act and ?other are of one run: the same actor doing the same thing to the same kind of thing.
(define-func (same-run ?act ?other)
  (and (eq ?act.subject ?other.subject)
       (eq ?act.label ?other.label)
       (eq (thing-kind ?act.target) (thing-kind ?other.target))))

; ?act began before ?other, a start he never saw coming last.
(define-func (began-before ?act ?other)
  (bind ?began (start-time ?act))
  (bind ?other-began (start-time ?other))
  (cond (case (unknown ?began) @false)
        (case (unknown ?other-began) @true)
        (else (< ?began ?other-began))))

; ?act began first of its run among ?acts.
(define-func (run-first ?act ?acts)
  (bind ?first @true)
  (for-each ?other ?acts
    (if (and (same-run ?act ?other) (began-before ?other ?act))
        (then (bind ?first @false) (break))))
  ?first)

; How many acts of ?act's run are among ?acts.
(define-func (run-count ?act ?acts)
  (bind ?count 0)
  (for-each ?other ?acts
    (if (same-run ?act ?other) (then (bind ?count (+ ?count 1)))))
  ?count)

; The act of ?acts that began last before ?act (?later @false), or first after it (?later @true);
; @nothing when none did.
(define-func (act-beside ?act ?acts ?later)
  (bind ?beside @nothing)
  (for-each ?other ?acts
    (bind ?side (cond (case ?later (began-before ?act ?other)) (else (began-before ?other ?act))))
    (bind ?nearer (cond (case (unsubstantial ?beside) @true)
                        (case ?later (began-before ?other ?beside))
                        (else (began-before ?beside ?other))))
    (if (and (neq ?other ?act) ?side ?nearer)
        (then (bind ?beside ?other))))
  ?beside)

; ?act begins a stretch of its run among ?acts: the act before it is of another run, or there is none.
(define-func (stretch-first ?act ?acts)
  (bind ?before (act-beside ?act ?acts @false))
  (cond (case (unsubstantial ?before) @true)
        (else (not (same-run ?act ?before)))))

; How many acts of ?act's run follow one another from ?act, nothing else between, ?act among them.
(define-func (stretch-count ?act ?acts)
  (bind ?count 1)
  (bind ?at ?act)
  (repeat (count ?acts)
    (bind ?at (act-beside ?at ?acts @true))
    (if (cond (case (unsubstantial ?at) @true) (else (not (same-run ?act ?at))))
        (then (break)))
    (bind ?count (+ ?count 1)))
  ?count)

; ?act begins a beat of the telling: what was going on, the first of its run; what happened, the
; first of a stretch.
(define-func (beat-first ?act ?acts ?progressive)
  (flip ?progressive (run-first ?act ?acts) (stretch-first ?act ?acts)))

; How many acts that begin beats, at the instant ?act began, come before ?act in ?acts.
(define-func (tie-index ?act ?acts ?progressive)
  (bind ?index 0)
  (for-each ?other ?acts
    (cond (case (eq ?other ?act) (break))
          (case (and (eq (start-time ?other) (start-time ?act)) (beat-first ?other ?acts ?progressive))
                (bind ?index (+ ?index 1)))))
  ?index)

; ?act is told after the ?beats told so far, the last of them begun at ?after, the ?ties-th of
; those begun then.
(define-func (told-later ?act ?acts ?progressive ?after ?ties ?beats)
  (bind ?began (start-time ?act))
  (cond (case (= ?beats 0) @true)
        (case (eq ?began ?after) (>= (tie-index ?act ?acts ?progressive) ?ties))
        (case (unknown ?after) @false)
        (case (unknown ?began) @true)
        (else (> ?began ?after))))

; The line a man told @self ?belief in, or @nothing when he saw it himself.
(define-func (told-line ?belief)
  (bind ?line @nothing)
  (for-each ?source (sources ?belief)
    (if (and (is-belief ?source) (eq ?source.label SAY))
        (then (bind ?line ?source) (break))))
  ?line)

; The beat ?said that tells ?act, hedged: told - by ?asker himself, @you, or by another - else as sure
; as @self is of it.
(define-func (hedged ?said ?act ?asker)
  (bind ?told (told-line ?act))
  (cond (case (not (is-belief ?told)) (as-sure-as ?said (belief-certainty ?act)))
        (case (eq ?told.subject ?asker) (set-msg-rider ?said /(told ?told @you)))
        (else (set-msg-rider ?said /(told ?told)))))

; How many acts of ?act's run @self holds in his habit of it - the most a merged memory of it stands
; for - or 1 when he holds no habit of it.
(define-func (habit-times ?act)
  (bind ?most 1)
  (bind ?label ?act.label)
  (for-each ?habit (every <ever-held ?act.subject ?label ? (where (same-run ?act @o))>:@o)
    (bind ?times (times ?habit))
    (if (> ?times ?most) (then (bind ?most ?times))))
  ?most)

; The beat ?said that tells ?act among ?acts, said as its telling counts it: a run said as what kept
; going on, a stretch with its count, a stretch of a run told before said again, and as he often does
; when he holds a habit of its run.
(define-func (counted ?said ?act ?acts ?progressive)
  (bind ?beat ?said)
  (bind ?run (cond (case ?progressive (run-count ?act ?acts)) (else (stretch-count ?act ?acts))))
  (if (and ?progressive (>= ?run k-kept-times)) (then (bind ?beat (set-msg-rider ?beat /(verb-aspect iterative)))))
  (if (and (not ?progressive) (> ?run 1)) (then (bind ?beat (set-msg-rider ?beat /(times ?run)))))
  (if (and (not ?progressive) (not (run-first ?act ?acts))) (then (bind ?beat (set-msg-rider ?beat /(again @true)))))
  (bind ?habit (habit-times ?act))
  (if (> ?habit 1) (then (bind ?beat (set-msg-rider ?beat /(habitual ?habit)))))
  ?beat)

; The telling of ?acts to ?asker, a line riding ?riders: what was going on when they say so
; (/(verb-aspect progressive)), else what happened. Its beats are the first of each run, in the order they
; began, the next each time the earliest not yet told. A beat of what happened says when it began,
; unless it would say the clock the beat before it said (ruling 18). When ?asker himself told him
; every one of them, he has nothing of his own to tell: "Only what you told me: that ..". @nothing when
; there is nothing to tell.
(define-func (acts-teller ?acts ?riders ?asker)
  (acts-teller-up-to ?acts ?riders ?asker k-told-beats))

; (going-on-through ?act ?acts) - another of ?acts began while ?act was going on: in an account it is
; the setting the later beat befell in, said as what was going on ("I was coming up Bond Street").
(define-func (going-on-through ?act ?acts)
  (bind ?got @false)
  (for-each ?other ?acts
    (if (and (neq ?other ?act) (> (start-time ?other) (start-time ?act))
             (< (start-time ?other) (end-time ?act)))
        (then (bind ?got @true) (break))))
  ?got)

; (acts-teller-up-to ?acts ?riders ?asker ?most) - acts-teller telling at most ?most beats.
(define-func (acts-teller-up-to ?acts ?riders ?asker ?most)
  (bind ?told (msg /utterable /reply ?riders))
  (bind ?progressive (eq (msg-rider ?told /verb-aspect) progressive))
  (bind ?account (eq (msg-rider ?told /telling) account))
  (bind ?only (formulaic /reply only-told-response))
  (bind ?after @nothing)
  (bind ?ties 0)
  (bind ?beats 0)
  (bind ?theirs 0)
  (bind ?last-when @nothing)
  (repeat ?most
    (bind ?next @nothing)
    (for-each ?act ?acts
      (if (and (beat-first ?act ?acts ?progressive)
               (told-later ?act ?acts ?progressive ?after ?ties ?beats)
               (cond (case (unsubstantial ?next) @true) (else (began-before ?act ?next))))
          (then (bind ?next ?act))))
    (if (unsubstantial ?next) (then (break)))
    (bind ?when (recalled-when /start ?next))
    (bind ?told-when (recalled-when /start /told ?next))
    (bind ?timed (and (not ?progressive) (not ?account) (not (unknown ?when)) (neq ?told-when ?last-when)))
    (bind ?said (flip ?timed (msg ?when ?next) (msg ?next)))
    (if (and ?account (going-on-through ?next ?acts))
        (then (bind ?said (set-msg-rider ?said /(verb-aspect progressive)))))
    (bind ?last-when ?told-when)
    (bind ?beat (flip ?account (account-beat ?next ?said) ?said))
    (bind ?told (add-func-arg ?told (counted (hedged ?beat ?next ?asker) ?next ?acts ?progressive)))
    (bind ?only (add-func-arg ?only ?next))
    (bind ?line (told-line ?next))
    (if (and (is-belief ?line) (eq ?line.subject ?asker)) (then (bind ?theirs (+ ?theirs 1))))
    (bind ?beats (+ ?beats 1))
    (bind ?ties (flip (eq (start-time ?next) ?after) (+ ?ties 1) 1))
    (bind ?after (start-time ?next)))
  (bind ?said (flip (= ?theirs ?beats) ?only ?told))
  (cond (case (= ?beats 0) @nothing)
        (case ?progressive (set-msg-rider (set-msg-rider ?said /(verb-aspect progressive)) /(telling list)))
        (case ?account (set-msg-rider ?said /(telling account)))
        (else (set-msg-rider ?said /(telling chain)))))

; The beat an account of what happened tells ?act in, ?said its beat as told so far: what @self saw
; another do is said as his seeing it (seen-beat), and a walk of his own made to do something with
; what it was for (purposed-beat).
(define-func (account-beat ?act ?said)
  (bind ?seen (and (neq ?act.subject @self) (saw-it ?act)))
  (bind ?own-walk (and (eq ?act.subject @self) (eq ?act.label go-to)))
  (bind ?purpose (cond (case ?own-walk (walk-purpose ?act)) (else @fail)))
  (bind ?scene (cond (case (and (eq ?act.subject @self) (eq ?act.label DISCOVER)) (scene-of ?act.target))
                     (else [])))
  (cond (case ?seen (seen-beat ?said ?act))
        (case (is-belief ?purpose) (purposed-beat ?said ?act ?purpose))
        (case (not (empty ?scene)) (scene-beat ?said ?act ?scene))
        (else ?said)))

; What @self took in of ?found when he came upon it: the happenings he holds of it that are no acts - he
; lies in a pool of blood, a pickaxe is stuck in him.
(define-func (scene-of ?found)
  (bind ?scene [])
  (for-each ?held (concat (every {?found (flag-labels happening) ? /ever})
                          (every {? (flag-labels happening) ?found /ever}))
    (if (not (is-act ?held)) (then (bind ?scene (concat ?scene ?held)))))
  ?scene)

; The beat ?said of the find ?act told with ?scene, what he took in of what he found: "and found Walter
; Pike, in a pool of blood, pickaxe in his back".
(define-func (scene-beat ?said ?act ?scene)
  (bind ?found (as-content-relation ?act))
  (bind ?with (formulaic with-scene ?found))
  (for-each ?state ?scene
    (bind ?with (add-func-arg ?with (as-content-relation ?state))))
  (msg ?with))

; (walk-purpose ?walk) - the act @self's walk ?walk was made for: the act among its causes, else the
; nearest task up them, past the intents and duties between - his walk up to a man to tell him a crime
; was made to report it. @fail for none.
(define-func (walk-purpose ?walk)
  (bind ?wp-cause (caused-by ?walk {@self ? ? ? /ever}))
  (cond (case (and (is-belief ?wp-cause) (is-act ?wp-cause)) ?wp-cause)
        (else (caused-by ?walk {@self ? ? ? /task /ever} /recurse))))

; The beat ?said of @self's walk ?act told with the act ?purpose it was made for: "I was coming up Bond
; Street to light Cooper's Passage" - a man going somewhere in order to do something says so.
(define-func (purposed-beat ?said ?act ?purpose)
  (bind ?walk (as-content-relation ?act))
  (bind ?for (as-content-relation ?purpose))
  (bind ?beat (msg (formulaic in-order-to ?walk ?for)))
  (flip (eq (msg-rider ?said /verb-aspect) progressive) (set-msg-rider ?beat /(verb-aspect progressive)) ?beat))

; @self saw ?act with his own eyes: one of its sources is his sight.
(define-func (saw-it ?act)
  (bind ?saw @false)
  (for-each ?source (sources ?act)
    (if (eq (sense ?source) observed) (then (bind ?saw @true) (break))))
  ?saw)

; How far off @self was when he saw ?act - near, distant or far - from where his eyes took it in to
; where it was; unsure when he cannot say.
(define-func (sight-band ?act)
  (bind ?metres (distance (perceived-from ?act) (place-of ?act)))
  (cond (case (unsubstantial ?metres) unsure)
        (case (<= ?metres k-near-sight-m) near)
        (case (<= ?metres k-far-sight-m) distant)
        (else far)))

; The beat ?said of ?act, said as @self saw another do it, and how far off he was: /(seen <band>).
(define-func (seen-beat ?said ?act)
  (set-msg-rider ?said /(seen (sight-band ?act))))

; What he saw done at ?where during ?when by anyone but himself, the acts ?seen describes, told to ?asker
; as what was going on, else that he was not there (or-absent).
(define-func (seen-teller ?asker ?seen ?where ?when)
  (or-absent (acts-teller (acts-seen ?seen) (/(verb-aspect progressive)) ?asker) ?where ?when))

; "What did you see there then?"
(define-func (what-seen ?asker ?where ?when)
  (seen-teller ?asker <seen-at ?where ?when> ?where ?when))

; The telling ?told of what he saw at ?where during ?when, else the three honest answers of a man who
; saw nothing: he was there and saw nothing (@nothing), he was somewhere else then ("I wasn't there"),
; or he holds nothing of where he was (@unknown).
(define-func (or-absent ?told ?where ?when)
  (cond (case (substantial ?told) ?told)
        (case (substantial (any <at @self ?where ?when>)) @nothing)
        (case (substantial (any <whereabouts @self ?when>)) (formulaic wasnt-there-response))
        (else @unknown)))

; What ?who was doing or did during ?when, his acts ?doing describes at the top of their chains, told
; to ?asker as ?riders say.
(define-func (doing-teller ?asker ?riders ?who ?when ?doing)
  (or-idle (acts-teller (top-acts ?doing) ?riders ?asker) ?who ?when))

; "What was he doing then?", told as what was going on (/(verb-aspect progressive)), or "what did he do
; then?", told as what happened ([]).
(define-func (what-done ?asker ?who ?when ?riders)
  (doing-teller ?asker ?riders ?who ?when <doing ?who ?when>))

; The telling ?told of what ?who was doing during ?when, else, when he holds no act of ?who then but
; was where he saw him, that ?who did not seem to be doing much (ruling 4); else what ?who is wont
; to do then (or-habit).
(define-func (or-idle ?told ?who ?when)
  (cond (case (substantial ?told) ?told)
        (case (substantial (any <doing ?who ?when (where (saw-it @o))>)) (formulaic idle-response ?who))
        (else (or-habit ?who ?when))))

; Where ?who was during ?when, the place ?whereabouts describes, else what ?who is wont to do then
; (or-habit).
(define-func (place-teller ?who ?when ?whereabouts)
  (bind ?where (highest /start ?whereabouts))
  (cond (case (unsubstantial ?where) (or-habit ?who ?when))
        (else ?where)))

; "Where was he then?" - the place of the latest episode of his begun then.
(define-func (where-was ?who ?when)
  (place-teller ?who ?when <whereabouts ?who ?when>))

; "Was he in Kilkenny on Sunday?" - whether the man holds an episode of ?who's during ?when at the place
; ?where means to him or at one he knows within it.
(define-func (was-at ?who ?where ?when ?asker)
  (prob <at ?who (held-place ?where ?asker) ?when>))

; The place ?where means to the man: the one he holds, a place said by its address resolved held-only as
; ?asker said it; @fail when he holds none it can mean.
(define-func (held-place ?where ?asker)
  (cond (case (is-object ?where) ?where)
        (case (is-address ?where) (named-held ?where ?asker))
        (else @fail)))

; The part of the day ?band of the day the event ?event describes began, past midnight for the night.
(define-func (band-of ?event ?band)
  (band-interval (start-time (any /most-substantial ?event)) ?band))

; "Where were you the night he died?"
(define-func (where-was-band-of ?who ?event ?band)
  (where-was ?who (band-of ?event ?band)))

; "When did it begin?" (Marcus 2026-12-21, Merlin docs/plans/natlang_chart_grammar_plan.md): of ?episodes, the
; episodes the question is about - (every D) of a description, (involving ?seen /per) of a sighting - the first the
; talk with ?asker told, reckoned from memory; when it told none, or ?last asks the last time, the last of them, said
; "the last time was .." when there were several or the last is asked; that he does not know, for none.
(define-func (when-began ?episodes ?asker ?last)
  (began-reply (first-told-of ?episodes ?asker) ?episodes ?last))

; when-began's answer: the time of ?told, the first of ?episodes the talk told, unless ?last asks the last time;
; else the last of them.
(define-func (began-reply ?told ?episodes ?last)
  (cond (case (and (not ?last) (is-belief ?told)) (reckoned-time ?told))
        (else (last-time-reply (latest-of ?episodes) (or ?last (> (count ?episodes) 1))))))

; The episode begun first, of his beliefs the lines of his talk with ?asker say, that is among ?episodes; @nothing when
; no line says one.
(define-func (first-told-of ?episodes ?asker)
  (bind ?talk (shared-talk ?asker))
  (bind ?first @nothing)
  (if (substantial ?talk)
      (then (for-each ?line (bb-public-read-keys ?talk bbk-line)
              (for-each ?one (said-beliefs ?line.target)
                (if (and (among ?one ?episodes) (or (nothing ?first) (< (start-time ?one) (start-time ?first))))
                    (then (bind ?first ?one)))))))
  ?first)

; Whether ?am-one is in the list ?am-list.
(define-func (among ?am-one ?am-list)
  (bind ?am-found @false)
  (for-each ?am-each ?am-list
    (if (eq ?am-each ?am-one) (then (bind ?am-found @true) (break))))
  ?am-found)

; The episode of the list ?lo-list begun last; @nothing for none.
(define-func (latest-of ?lo-list)
  (bind ?lo-latest @nothing)
  (for-each ?lo-one ?lo-list
    (if (or (nothing ?lo-latest) (> (start-time ?lo-one) (start-time ?lo-latest)))
        (then (bind ?lo-latest ?lo-one))))
  ?lo-latest)

; when-began's answer of ?episode when the talk told none of its episodes: when it began, reckoned; "The last time
; was at eight" when ?said-last; that he does not know, when he holds none or no longer knows when it began.
(define-func (last-time-reply ?episode ?said-last)
  (bind ?when (flip (is-belief ?episode) (recalled-when /start ?episode) @unknown))
  (cond (case (not (is-belief ?episode)) (msg /utterable /reply @unknown))
        (case (not ?said-last) (reckoned-time ?episode))
        (case (unknown ?when) (msg /utterable /reply @unknown))
        (else (msg /utterable /reply (formulaic last-time ?when)))))

; "When did that happen?" - the first beat of the line ?that, the last in the talk that asserted something, reckoned
; from his memory of it.
(define-func (when-that ?that)
  (reckoned-time (said-episode ?that)))

; His memory of the first thing the line ?that, the last in the talk that asserted something, says: the first of his
; beliefs it says (said-beliefs) - of a telling, its first beat ("I was coming up Bond Street to light Cooper's
; Passage"); @nothing when it says none of his. More than one expression, so a question's unwinding keeps its call
; and the line is read by the man asked, never by the player's parse.
(define-func (said-episode ?that)
  (bind ?said (flip (is-belief ?that) (said-beliefs ?that.target) []))
  (cond (case (> (count ?said) 0) (nth 0 ?said))
        (else @nothing)))

; HABIT (W1 C3) - when nothing he holds of that time answers: the places ?who frequents in the
; parts of the day ?when reaches into, the habit tally's {?who frequent <building> <part of the
; day>}, at most k-told-habits. He does not know - or, placing himself somewhere else then, he
; was not there - but she is in the Red Lion most evenings. @unknown when no habit answers either.
(define-func (or-habit ?who ?when)
  (bind ?habits (every <frequents ?who ? ? (where (part-during @o.auxiliary ?when))>:@o))
  (bind ?mine (highest /start <whereabouts @self ?when>))
  (bind ?elsewhere (substantial ?mine))
  (for-each ?habit ?habits
    (if (and ?elsewhere (spatial ?mine building ?habit.target))
        (then (bind ?elsewhere @false))))
  (bind ?opener (flip ?elsewhere wasnt-there-habit-response dont-know-habit-response))
  (bind ?said (formulaic /reply ?opener))
  (bind ?told 0)
  (for-each ?habit ?habits
    (if (< ?told k-told-habits)
        (then (bind ?said (add-func-arg ?said ?habit))
              (bind ?told (+ ?told 1)))))
  (flip (= ?told 0) @unknown ?said))

; How @self knows what ?that states, the line "that" means in his talk with ?asker, asked who told
; him (?asked who) or how he knows (how): a line another said is that man's telling - "You did, just
; now", "Silas Brennan told me"; a line of his own, who told him the first of its beats he was told -
; or nobody did, he saw it himself. @unknown when ?that is no line.
(define-func (source-teller ?asker ?asked ?that)
  (bind ?talk (shared-talk ?asker))
  (bind ?own (and (is-belief ?that) (eq ?that.subject @self)))
  (bind ?source (flip (and (is-belief ?that) (not ?own)) ?that @nothing))
  (if ?own
      (then
        (for-each ?beat (msg-sentences /whole ?that.target)
          (bind ?told (beat-source-line ?beat))
          (if (is-belief ?told)
              (then (bind ?source ?told) (break))))))
  (if (and ?own (matches ?that.target (formulaic only-told-response ?..)))
      (then (for-each ?told (beliefs-saying (nth k-formulaic-payload-field ?that.target))
              (bind ?source (told-line ?told))
              (if (is-belief ?source) (then (break))))))
  (cond (case (and (is-belief ?source) (eq ?source.subject ?asker)) (told-by-you ?source ?talk ?asked))
        (case (is-belief ?source) (formulaic told-by-response ?asked ?source.subject))
        (case ?own (formulaic saw-it-response ?asked))
        (else @unknown)))

; ?asker told it him, said as the answer ?asked asks it: "You did" / "You told me", and "just now"
; when the line ?line was said in ?talk.
(define-func (told-by-you ?line ?talk ?asked)
  (flip (eq (said-in ?line) ?talk)
        (formulaic told-by-you-response ?asked just-now)
        (formulaic told-by-you-response ?asked)))

; The line that told @self the beat ?beat, or @nothing when he saw it: its /(told <line> ..) rider.
(define-func (beat-source-line ?beat)
  (bind ?told (msg-rider ?beat /told))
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
(define-func (what-happened ?asker ?when)
  (happened-teller ?asker <happenings (around ?when k-what-happened-margin-minutes)>))

; (around ?when ?minutes) - the interval ?when spans, widened by ?minutes on either side; ?when itself
; when it is no interval (the @then of a talk about no time yet), so the question waits on what is meant.
(define-func (around ?when ?minutes)
  (cond (case (is-interval ?when)
          (interval (- (start-time ?when) (seconds ?minutes min)) (+ (end-time ?when) (seconds ?minutes min))))
        (else ?when)))

; (happened-teller ?asker ?happenings) - the happenings ?happenings describes, told to ?asker in the
; order they began, as his account (/(telling account)): ordered by its beats, no clock said. A
; happening done for another is told too, with what it was for (account-beat): a walk with its purpose,
; the step that ended it as where he came to. What he did to talk with ?asker, or to come and tell him,
; is the telling, not the account: his walk up to ?asker is told last, as one beat with what it was for
; - "Then I came to see you, to report the crime" - and nothing he did once he set out on it is.
(define-func (happened-teller ?asker ?happenings)
  (bind ?ht-talk (shared-talk ?asker))
  (bind ?ht-walk (walk-up ?asker ?happenings))
  (bind ?acts (every ?happenings
                     (where (and (is-act @o) (not (has-flag @o expressive))
                                 (unsubstantial (caused-by @o {@self attend-talk ?ht-talk /ever} /recurse))
                                 (unsubstantial (caused-by @o {@self intent {@self SAY ? ?asker} /ever} /recurse))
                                 (or (unsubstantial ?ht-walk) (began-before @o ?ht-walk))))))
  (bind ?told (acts-teller-up-to ?acts (/(telling account)) ?asker (count ?acts)))
  (bind ?ht-dead (mourned ?acts))
  (bind ?ht-told (cond (case (unsubstantial ?ht-dead) ?told)
                       (else (add-func-arg ?told (msg (formulaic god-rest ?ht-dead))))))
  (bind ?ht-came (came-to-tell ?ht-walk))
  (bind ?ht-told (cond (case (or (unsubstantial ?ht-told) (unsubstantial ?ht-came)) ?ht-told)
                       (else (add-func-arg ?ht-told ?ht-came))))
  (cond (case (or (unsubstantial ?told) (eq ?ht-told ?told)) ?told)
        (else (set-msg-rider ?ht-told /(telling account)))))

; (walk-up ?asker ?happenings) - @self's walk up to ?asker among ?happenings, made for an act of his - to
; tell him something; @nothing when he made none.
(define-func (walk-up ?asker ?happenings)
  (bind ?wu-walk @nothing)
  (for-each ?walk (every ?happenings (where (and (eq @o.subject @self) (eq @o.label go-to) (is-object @o.target) (eq @o.target ?asker))))
    (if (is-belief (walk-purpose ?walk)) (then (bind ?wu-walk ?walk) (break))))
  ?wu-walk)

; (came-to-tell ?walk) - the beat that tells @self's walk ?walk up to a man, with the act it was for: "Then I
; came to see you, to report the crime"; @nothing for no walk.
(define-func (came-to-tell ?walk)
  (cond (case (unsubstantial ?walk) @nothing)
        (else (bind ?ctt-went (as-content-relation ?walk))
              (bind ?ctt-done (as-content-relation (walk-purpose ?walk)))
              (bind ?ctt-came (formulaic in-order-to ?ctt-went ?ctt-done))
              (msg (formulaic then ?ctt-came)))))

; The man @self tells of finding dead among ?acts whom he held dear, his death said with a blessing; @nothing
; when he found none.
(define-func (mourned ?acts)
  (bind ?dear @nothing)
  (for-each ?act ?acts
    (bind ?found ?act.target)
    (if (and (eq ?act.subject @self) (eq ?act.label DISCOVER)
             (substantial (any {?found condition dead /ever}))
             (substantial (any {@self like-feeling|care-feeling|respect-feeling ?found /ever})))
        (then (bind ?dear ?found) (break))))
  ?dear)

; (who-was-around ?asker ?where ?when ?else) - "who was there?" of the matter at hand: every man he holds at
; ?where from k-what-happened-margin-minutes before ?when to as long after, besides ?asker and himself -
; told by what he holds each living man doing there, in the order it began: a man he knows only
; by sight is told by what he saw him do. Men he holds no act of are named. "Who else" (?else) leaves out
; the men the talk with ?asker has named already; when it leaves out every one, he says there was nobody
; else, and who there was: "Nobody. The only people I saw were Walter and the man."
(define-func (who-was-around ?asker ?where ?when ?else)
  (around-teller ?asker <who-there ?where (around ?when k-what-happened-margin-minutes) ?asker>
                 (around ?when k-what-happened-margin-minutes) ?else))

; (around-teller ?asker ?men ?window ?else) - who-was-around's telling.
(define-func (around-teller ?asker ?men ?window ?else)
  (bind ?at-named (flip ?else (bb-read-keys (shared-talk ?asker) bbk-mention) []))
  (bind ?at-all [])
  (bind ?at-men [])
  (bind ?at-acts [])
  (for-each ?man (every ?men)
    (bind ?at-other (and (neq ?man @self) (neq ?man ?asker)))
    (if ?at-other (then (bind ?at-all (concat ?at-all [?man]))))
    (if (and ?at-other (not (in-list ?at-named ?man))
             (unsubstantial (any {?man condition dead /(during ?window)})))
        (then (bind ?at-men (concat ?at-men [?man]))
              (bind ?at-acts (concat ?at-acts (top-acts <doing ?man ?window>))))))
  (cond (case (not (empty ?at-acts)) (acts-teller-up-to ?at-acts [] ?asker (count ?at-acts)))
        (case (not (empty ?at-men)) ?at-men)
        (case (and ?else (not (empty ?at-all))) (formulaic none-else ?at-all))
        (else @nothing)))

; (looks-teller ?asker ?asked) - "Can you describe him?": how the man ?asked means to @self looks, as he
; holds it - each fact a description of his looks tells (describing-label .. looks), said of when he saw
; him. A look made in poor light is told with the light, what he made out of it sure and what he took
; less sure apart: "The light was dim, but I could make out that he was tall. And it looked like he was
; limping." @unknown when he holds nothing of how the man looks.
(define-func (looks-teller ?asker ?asked)
  (bind ?lt-man (asked-man ?asked ?asker))
  (bind ?lt-sure [])
  (bind ?lt-unsure [])
  (if (is-object ?lt-man)
      (then
        (for-each ?fact (every {?lt-man ? ? ? /ever /prob?})
          (if (describing-label ?fact.label looks)
              (then
                (if (eq (belief-certainty ?fact) @true)
                    (then (bind ?lt-sure (concat ?lt-sure [?fact])))
                    (else (bind ?lt-unsure (concat ?lt-unsure [?fact])))))))))
  (bind ?lt-light (sighting-light ?lt-man))
  (bind ?lt-poor (and (substantial ?lt-light) (neq ?lt-light lit)))
  (bind ?lt-made-out (looks-said (looks-seen ?lt-man ?lt-sure)))
  (bind ?lt-looked (looks-said (looks-seen ?lt-man ?lt-unsure)))
  (bind ?lt-some-sure (not (empty ?lt-sure)))
  (bind ?lt-some-unsure (not (empty ?lt-unsure)))
  (cond (case (and (not ?lt-some-sure) (not ?lt-some-unsure)) @unknown)
        (case (and ?lt-poor ?lt-some-sure ?lt-some-unsure) (formulaic made-out ?lt-light ?lt-made-out ?lt-looked))
        (case (and ?lt-poor ?lt-some-sure) (formulaic made-out ?lt-light ?lt-made-out))
        (case (not ?lt-some-sure) (formulaic looked-like ?lt-looked))
        (case (not ?lt-some-unsure) (looks-told ?lt-man ?lt-sure []))
        (else (looks-told ?lt-man ?lt-sure [(formulaic looked-like ?lt-looked)]))))

; (looks-told ?man ?looks ?after) - the beliefs ?looks of how ?man looks that @self volunteers, told as
; an account a look a sentence (looks-seen), then the sentences ?after.
(define-func (looks-told ?man ?looks ?after)
  (bind ?lt-told (concat (looks-seen ?man (volunteered ?man ?looks (speaker-voice))) ?after))
  (set-msg-rider (with-sentences (msg /utterable /reply) ?lt-told) /(telling account)))

; (looks-seen ?man ?looks) - each belief of ?looks of how ?man looks, said of when he was seen.
(define-func (looks-seen ?man ?looks)
  (bind ?ls-said [])
  (for-each ?look ?looks
    (bind ?ls-label ?look.label)
    (bind ?ls-look ?look.target)
    (bind ?ls-said (concat ?ls-said [(quote {?man /past ?ls-label ?ls-look})])))
  ?ls-said)

; (looks-said ?looks) - the facts of a man's looks ?looks said as one: the fact alone, else all of them.
(define-func (looks-said ?looks)
  (flip (= (count ?looks) 1) (head ?looks) ?looks))

; (sighting-light ?man) - how lit @self held the space he saw ?man do something in, at the darkest; @nothing
; when he holds no light of any.
(define-func (sighting-light ?man)
  (bind ?sl-light @nothing)
  (for-each ?seen (every <ever-held ?man ? ?>:@o)
    (if (and (is-act ?seen) (saw-it ?seen))
        (then
          (bind ?sl-held (any /most-substantial {(room-of (place-of ?seen)) light-level ?}))
          (if (is-belief ?sl-held)
              (then
                (cond (case (eq ?sl-held.target unlit) (bind ?sl-light unlit))
                      (case (neq ?sl-light unlit) (bind ?sl-light ?sl-held.target))))))))
  ?sl-light)
