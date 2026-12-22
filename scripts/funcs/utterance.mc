; ----------------------------------------------------------------------------
; utterance.mc - THE VET (Merlin docs/plans/deception_plan.md, "Choosing what to say", "The answer",
; "Recording the lie"): every line @self says or writes is drafted by what he wants and passes
; (formulate-utterance ?draft ?listener ?intent) on its way. A draft that tells ?listener nothing that costs him
; is said as drafted; one that does is weighed against what he could say instead - the refusal, the
; rewordings a lie is made of (funcs/lies.mc), or, for a line nobody asked for, saying nothing - by what
; each costs him: E what ?listener knowing a belief brings on him, R the relief of telling, L the lie's
; own cost, p the chance it is caught, S what refusing raises. The chosen line is then voiced: how he
; names its men and describes its men and places as he speaks to ?listener (with-name-forms;
; with-descriptions, funcs/describe.mc), in his own words (with-variation, funcs/variation.mc), registered
; and regarded (voice-line, rules/drivers/say-driver.mc).
; It reads no want: what he wants prices the proposals at selection.
; ----------------------------------------------------------------------------

; The lie's own cost, at its most: a man of every scruple (compassion and politeness, no
; machiavellianism or psychopathy).
(define-const k-lie-distaste 60.0)
; What lying to a man he warms to adds to it, at the warmest.
(define-const k-lie-warmth 40.0)
; What being known a liar costs him, on top of what the lie hid.
(define-const k-known-liar 150.0)
; The links the detective works by (funcs/links.mc): motive, means, opportunity, a broken story.
(define-const k-crime-links 4.0)
; The chance a false claim is put to someone who can contradict it: someone he holds was there, or a
; party to the act it says; anyone else - a story out of his ordinary life invites the question, one
; his habit tells less than an ordinary one.
(define-const k-asked-in-matter 0.5)
(define-const k-asked-anyone 0.1)
(define-const k-asked-habit 0.05)
(define-const k-asked-unusual 0.25)
; The intellect at which a man foresees in full who could be asked of a story; a duller man weighs his
; stories more alike.
(define-const k-keen-intellect 0.5)
; What asking who said a thing costs the most anxious man: calling a bluff takes nerve.
(define-const k-bluff-call-nerve 450.0)
; What refusing to answer raises in itself: the suspicion any refusal draws. What it raises of a crime
; is refusal-suspects's, toward an officer or anyone.
(define-const k-refusal-suspicion 20.0)
; What refusing a man costs in rapport, at the closest (Marcus 2026-12-01): "I'd rather not say" to a
; close friend stings.
(define-const k-refusal-rapport 150.0)
; The share of a crime's whole penalty refusing to speak of it raises: the listener's suspicion of the
; act itself, since refusing invites the question of what is hidden (Marcus 2026-12-01).
(define-const k-refusal-suspects 0.3)
; How much less a refusal raises when its reason appeals to a norm both men hold (decorum, the dead).
(define-const k-norm-reason-suspicion 0.3)
; The rebuff's terms (deception plan, "Refusals, rebuffs and reasons"): the warmth lost toward a man
; whose regard he needs, at most; how far an improper question licenses it; what being pressed again
; after a refusal costs, which the rebuff saves; how much less suspicion indignation raises over an
; improper matter; what venting his affront is worth, at most; its rudeness, at most.
(define-const k-rebuff-warmth 120.0)
(define-const k-improper-license 0.7)
(define-const k-pressed-again 30.0)
(define-const k-indignation-believed 0.5)
(define-const k-rebuff-expression 80.0)
(define-const k-rebuff-rudeness 90.0)
; What drink past staggering can make a lie seem cheaper or dearer than it is, at its most (deception
; plan, "Drink": the lie is the one candidate that needs a clear head), and the grain of its draw.
(define-const k-drink-noise 150.0)
(define-const k-drink-noise-grain 100)

; (formulate-utterance ?draft ?listener ?intent) - [<line> <cost> <lies>]: the line @self says for the
; draft ?draft to ?listener (a man, a talk, or @nothing for nobody in particular), for the intent ?intent
; (@nothing for a writing), voiced as he says it, or @nothing when he had better say nothing; what saying
; it costs him; and the beliefs it lies about. A confession (confessing) is said as drafted.
(define-func formulate-utterance (?draft ?listener ?intent)
  (bind (cond (case (confessing ?intent ?draft) [?draft 0.0 []])
              (else (vetted-choice ?draft ?listener)))
        ?choice)
  (bind (nth 0 ?choice) ?chosen)
  (bind (cond (case (substantial ?chosen) (voice-line (with-variation (with-descriptions (with-name-forms ?chosen) ?listener) ?listener) ?listener))
              (else @nothing))
        ?line)
  [?line (nth 1 ?choice) (nth 2 ?choice)])

; (confessing ?intent ?draft) - the line ?draft is said for the intent ?intent his guilt for a crime the
; line tells of caused (rules/intenders/confess-intender.mc): a confession, a decision already made,
; passed as drafted - the one line that tells the truth of a crime (RULED Marcus 2026-12-01, 7.1 (a)).
(define-func confessing (?intent ?draft)
  (bind @false ?confess)
  (if (is-belief ?intent)
      (then (for-each ?belief (said-beliefs ?draft)
              (bind (crime-root ?belief) ?crime)
              (if (and (substantial ?crime) (substantial (caused-by ?intent {@self emotion guilt ?crime})))
                  (then (bind @true ?confess) (break))))))
  ?confess)

; (with-name-forms ?draft) - ?draft carrying how @self names each man it names, in its name-forms rider:
; the man, his term of reference (term-of-reference, funcs/address.mc), and the word said after an honorific
; (name-after-honorific), @nothing when the term is no honorific.
(define-func with-name-forms (?draft)
  (bind [] ?forms)
  (for-each ?person (said-persons ?draft)
    (bind (term-of-reference ?person) ?term)
    (bind (cond (case (is-kind ?term) (name-after-honorific ?person ?term)) (else @nothing)) ?after)
    (bind (concat ?forms [[?person ?term ?after]]) ?forms))
  (cond (case (empty ?forms) ?draft)
        (else (set-msg-rider ?draft /(name-forms ?forms)))))

(define-func vetted-line (?vetted)
  (nth 0 ?vetted))

(define-func vetted-cost (?vetted)
  (nth 1 ?vetted))

(define-func vetted-lies (?vetted)
  (nth 2 ?vetted))

; (vetted-choice ?draft ?listener) - [<line> <cost> <lies>], unvoiced: the draft itself at no cost when
; it tells ?listener nothing that costs @self (costly-said, the fast path), else the cheapest of what
; he could say instead (best-utterance).
(define-func vetted-choice (?draft ?listener)
  (bind (costly-said ?draft ?listener) ?costly)
  (cond (case (empty ?costly) [?draft 0.0 []])
        (else (best-utterance ?draft ?listener ?costly))))

; (best-utterance ?draft ?listener ?costly) - of the lines @self could say for ?draft, whose beliefs
; ?costly cost him to tell ?listener, the one that costs least, [<line> <cost> <lies>]. A reply weighs
; the truth, the refusal, "I don't know" and the rewordings the draft admits; a line nobody asked for,
; the truth, leaving the costly out, and saying nothing. The truth is never offered when it tells a
; belief kept for a grave crime (grave-crime-kept-in): nobody tells anyone of a killing, however he
; trusts him; a lesser crime is weighed like any secret; a confession is its own path. A statement
; that puts him somewhere and names no source (unsourced-sighting) may be answered by asking who said it.
(define-func best-utterance (?draft ?listener ?costly)
  (bind (sober-share) ?sober)
  (bind 0.0 ?exposure)
  (for-each ?belief ?costly
    (bind (+ ?exposure (* ?sober (disclosure-cost ?belief ?listener))) ?exposure))
  (bind (replied-to ?draft) ?asked)
  (bind (+ (* ?sober (lie-cost ?listener)) (drink-noise ?asked)) ?lie)
  (bind [?draft (- ?exposure (line-worth ?draft ?listener)) []] ?truth)
  (bind (grave-crime-kept-in ?costly) ?unsayable)
  (bind (omit-lie ?draft ?costly) ?omitted)
  (cond
    (case (is-belief ?asked)
      (bind (+ (* ?sober k-refusal-suspicion) (refusal-rapport ?listener) (refusal-suspects ?costly ?listener)) ?refusal)
      (bind [(as-reply-to (refusal-line ?asked ?listener) ?asked) ?refusal []] ?best)
      (if (not ?unsayable) (then (bind (better ?best ?truth) ?best)))
      (bind (refused-with-reason ?costly ?listener) ?reasoned)
      (if (substantial ?reasoned)
          (then (bind (better ?best [(as-reply-to ?reasoned ?asked) (* k-norm-reason-suspicion ?refusal) []]) ?best)))
      (bind (better ?best [(as-reply-to (formulaic answer-rebuff) ?asked) (rebuff-cost ?costly ?listener ?refusal ?sober) []])
            ?best)
      (bind (better ?best [(ignorance-lie ?draft) (+ ?lie (ignorance-suspicion ?draft ?refusal)) ?costly]) ?best)
      (if (said-yes ?draft)
          (then (bind (better ?best (scored-lie (deny-lie ?draft) ?listener ?lie ?exposure ?costly)) ?best)))
      (bind (whereabouts-said ?draft) ?where)
      (if (is-content-relation ?where)
          (then (for-each ?elsewhere (elsewhere-lies ?where.subject (what-interval ?where))
                  (bind (better ?best (scored-lie (whereabouts-moved ?draft ?where ?elsewhere) ?listener ?lie ?exposure ?costly)) ?best))
                (for-each ?activity (activity-lies ?where)
                  (bind (better ?best (scored-lie (msg-keeping ?draft [?activity]) ?listener ?lie ?exposure ?costly)) ?best))
                (for-each ?alibi (opportunity-explanations ?costly ?listener)
                  (bind (better ?best (scored-lie (msg-keeping ?draft ?alibi) ?listener ?lie ?exposure ?costly)) ?best))))
      (if (unsourced-sighting ?asked)
          (then (bind (better ?best [(as-reply-to (qs /utterable (source-teller @self who-question @that)) ?asked) (bluff-call-cost) []]) ?best)))
      (for-each ?excuse (innocent-explanations ?costly ?listener)
        (bind (better ?best (scored-lie (msg-keeping ?draft [?excuse]) ?listener ?lie ?exposure ?costly)) ?best))
      (bind (shaded-line ?draft ?costly) ?shaded)
      (if (substantial ?shaded)
          (then (bind (better ?best (scored-lie ?shaded ?listener ?lie ?exposure ?costly)) ?best)))
      (if (said-some ?omitted)
          (then (bind (better ?best [?omitted ?lie ?costly]) ?best))))
    (else
      (bind [@nothing 0.0 []] ?best)
      (if (not ?unsayable) (then (bind (better ?best ?truth) ?best)))
      (if (said-some ?omitted)
          (then (bind (better ?best [?omitted (- ?lie (line-worth ?omitted ?listener)) ?costly]) ?best)))))
  ?best)

; (line-worth ?line ?audience) - what saying ?line earns @self toward those ?audience reaches, the
; most it earns toward any of them (told-worth over the beliefs it says).
(define-func line-worth (?line ?audience)
  (bind (said-beliefs ?line) ?beliefs)
  (bind 0.0 ?worth)
  (for-each ?listener (hearers-of ?audience)
    (bind (max ?worth (told-worth ?beliefs ?listener)) ?worth))
  ?worth)

; (better ?held ?other) - of two [<line> <cost> <lies>], the one that costs less, ?held on a tie.
(define-func better (?held ?other)
  (flip (< (nth 1 ?other) (nth 1 ?held)) ?other ?held))

; (scored-lie ?line ?listener ?lie ?exposure ?costly) - [?line <cost> ?costly]: what saying the false
; ?line costs @self - the lie's own cost ?lie, and, as likely as any false claim it makes is caught
; (caught-chance, as cornered as he is over the crime behind ?costly), what it hid ?exposure and being
; known a liar.
(define-func scored-lie (?line ?listener ?lie ?exposure ?costly)
  (bind (cornered-share ?costly ?listener) ?cornered)
  (bind (foresight) ?foresight)
  (bind 0.0 ?caught)
  (for-each ?claim (said-content-relations ?line)
    (bind (max ?caught (caught-chance ?claim ?listener ?cornered ?foresight)) ?caught))
  [?line (+ ?lie (* ?caught (+ ?exposure k-known-liar))) ?costly])

; (cornered-share ?costly ?audience) - how cornered @self is toward those ?audience reaches over the
; crime the beliefs ?costly are kept for: the share of the four links (links-known, funcs/links.mc) the
; most cornering of them holds. A man who holds more of them tests every answer harder, so it is the
; chance a lie to him that someone could contradict is caught besides what the claim itself risks
; (caught-chance); nothing when no crime is behind them (crime-behind, funcs/links.mc).
(define-func cornered-share (?costly ?audience)
  (bind 0.0 ?share)
  (for-each ?belief ?costly
    (bind (crime-behind ?belief ?audience) ?crime)
    (if (substantial ?crime)
        (then (for-each ?hearer (hearers-of ?audience)
                (bind (max ?share (/ (* /float 1.0 (links-known ?hearer ?crime)) k-crime-links)) ?share)))))
  ?share)

; (caught-chance ?claim ?audience ?cornered ?foresight) - the chance the claim ?claim is found false:
; certain when a man it is said to can contradict it; likely when someone @self holds was there then
; can, or when it says an act done with another party (other-party: "I gave it away", "someone stole
; it"), who can be asked; else as likely as it is looked into (asked-chance). Being cornered, ?cornered,
; raises it only for a claim someone could contradict - those, one placed at a public venue, whose
; people could be asked, and one of him and another man, whom or whose people could be (checkable).
; What he cannot foresee, ?foresight short of all, he weighs as plain.
(define-func caught-chance (?claim ?audience ?cornered ?foresight)
  (bind (hearers-of ?audience) ?hearers)
  (bind @false ?told-false)
  (for-each ?listener ?hearers
    (if (contradicted ?claim ?listener) (then (bind @true ?told-false) (break))))
  (bind ?claim.label ?label)
  (bind (and (says-so ?claim) (is-act ?claim) (has-flag ?label other-party)) ?party)
  (cond (case ?told-false 1.0)
        (case (contradicted-there ?claim ?hearers) (either-chance k-asked-in-matter ?cornered))
        (case ?party (either-chance (foreseen-chance k-asked-in-matter ?foresight) (* ?cornered ?foresight)))
        (case (checkable ?claim ?hearers) (either-chance (foreseen-chance (asked-chance ?claim) ?foresight) (* ?cornered ?foresight)))
        (else (foreseen-chance (asked-chance ?claim) ?foresight))))

; (checkable ?claim ?hearers) - someone @self knows of none of could still put the claim ?claim to the
; test: it is placed at a public venue, whose people could be asked, or it is of its subject and another
; man besides ?hearers - a bond, a debt, a stance - whom, or whose people, could be.
(define-func checkable (?claim ?hearers)
  (bind (flip (is-object (place-of ?claim)) (place-of ?claim) @nothing) ?place)
  (bind @false ?checked)
  (if (is-object ?place) (then (bind (has-flag (kind ?place) public-space) ?checked)))
  (for-each ?other [(flip (is-object ?claim.target) ?claim.target @nothing) (flip (is-object ?claim.auxiliary) ?claim.auxiliary @nothing)]
    (if (and (is-object ?other) (neq ?other @self) (neq ?other ?claim.subject) (not (holds-item ?hearers ?other))
             (is-a ?other human))
        (then (bind @true ?checked))))
  ?checked)

; (asked-chance ?claim) - the chance the claim ?claim, which nobody @self knows of could contradict, is
; looked into: least at a place its subject's habit puts him in that part of the day, most for an act
; @self holds he never did, else plain.
(define-func asked-chance (?claim)
  (bind ?claim.subject ?subject)
  (bind ?claim.label ?label)
  (bind (flip (is-object (place-of ?claim)) (place-of ?claim) @nothing) ?place)
  (bind @false ?habitual)
  (if (and (is-object ?subject) (is-object ?place))
      (then (bind (substantial (any <frequents ?subject ?place ? (where (part-during @o.auxiliary (what-interval ?claim)))>:@o)) ?habitual)))
  (cond (case ?habitual k-asked-habit)
        (case (and (is-act ?claim) (is-object ?subject) (unsubstantial (any <ever-held ?subject ?label ?>))) k-asked-unusual)
        (else k-asked-anyone)))

; (foreseen-chance ?chance ?foresight) - the chance ?chance as a man who foresees ?foresight of it weighs
; it: what it holds beyond the plain k-asked-anyone, in that share.
(define-func foreseen-chance (?chance ?foresight)
  (+ k-asked-anyone (* ?foresight (- ?chance k-asked-anyone))))

; (either-chance ?one ?other) - the chance either of two chances comes to pass.
(define-func either-chance (?one ?other)
  (- 1.0 (* (- 1.0 ?one) (- 1.0 ?other))))

; (foresight) - how far @self foresees who could be asked of a story: in full at k-keen-intellect, less
; as he is duller.
(define-func foresight ()
  (any /most-substantial {@self intellect ?intellect=0.5})
  (clamp (/ ?intellect k-keen-intellect) 0.0 1.0))

; (unsourced-sighting ?line) - the statement ?line puts @self at a place, what only a man who saw him
; there could tell, and names nobody who knows it ("Joseph Lane saw you .." is a (set-knows ..)):
; "someone saw you on the cove path", "you were on the cove path" - a claim whose source he can ask after.
(define-func unsourced-sighting (?line)
  (bind @false ?sighting)
  (bind @false ?sourced)
  (if (and (is-belief ?line) (not (matches ?line.target (qs ?..))))
      (then (for-each ?sentence (msg-sentences ?line.target)
              (cond (case (eq-func-name ?sentence set-knows) (bind @true ?sourced))
                    (case (and (is-content-relation ?sentence) (is-object ?sentence.subject) (eq ?sentence.subject @self)
                               (says-so ?sentence) (substantial (place-of ?sentence)))
                          (bind @true ?sighting))))))
  (and ?sighting (not ?sourced)))

; (bluff-call-cost) - what asking who said it costs @self: his nerves - volatility and withdrawal against
; the boldness of psychopathy - in k-bluff-call-nerve; a question claims nothing, so nothing else.
(define-func bluff-call-cost ()
  (any /most-substantial {@self volatility ?volatility=0.5})
  (any /most-substantial {@self withdrawal ?withdrawal=0.5})
  (any /most-substantial {@self psychopathy ?psychopathy=0.5})
  (* k-bluff-call-nerve (/ (+ (/ (+ ?volatility ?withdrawal) 2.0) (- 1.0 ?psychopathy)) 2.0)))

; (contradicted-there ?claim ?hearers) - someone besides @self and the men ?hearers whom @self holds at
; the claim's place in its time, or where its subject was then (who saw him there), could contradict it.
(define-func contradicted-there (?claim ?hearers)
  (bind @false ?there)
  (if (is-object (place-of ?claim))
      (then
        (bind (place-of ?claim) ?place)
        (bind (what-interval ?claim) ?when)
        (bind (every <at ? ?place ?when /(limit k-memories-weighed)>:@o) ?held)
        (bind ?claim.subject ?subject)
        (if (is-object ?subject)
            (then (for-each ?was (every <doing ?subject ?when /(limit k-memories-weighed)>)
                    (bind (place-of ?was) ?where)
                    (if (is-object ?where)
                        (then (bind (concat ?held (every <at ? ?where (what-interval ?was) /(limit k-memories-weighed)>:@o)) ?held))))))
        (for-each ?each ?held
          (bind ?each.subject ?other)
          (if (and (is-object ?other) (neq ?other @self) (neq ?other ?subject) (not (holds-item ?hearers ?other))
                   (contradicted ?claim ?other))
              (then (bind @true ?there) (break))))))
  ?there)

; (lie-cost ?audience) - what lying to those ?audience reaches costs @self himself: his scruple -
; compassion and politeness raise it, machiavellianism and psychopathy lower it - and his warmth toward
; the one of them he warms to most.
(define-func lie-cost (?audience)
  (any /most-substantial {@self compassion ?compassion=0.5})
  (any /most-substantial {@self politeness ?politeness=0.5})
  (any /most-substantial {@self machiavellianism ?machiavellianism=0.5})
  (any /most-substantial {@self psychopathy ?psychopathy=0.5})
  (bind (/ (+ ?compassion ?politeness (- 1.0 ?machiavellianism) (- 1.0 ?psychopathy)) 4.0) ?scruple)
  (bind 0.0 ?warmth)
  (for-each ?listener (hearers-of ?audience)
    (bind (max ?warmth (clamp (stance-band ?listener warmth) 0.0 1.0)) ?warmth))
  (+ (* k-lie-distaste ?scruple) (* k-lie-warmth ?warmth)))

; (refusal-line ?asked ?audience) - how @self refuses the question ?asked: "I'd rather not say", or,
; asked the same again by a man he refused it before, closing it in words (refused-before).
(define-func refusal-line (?asked ?audience)
  (flip (refused-before ?asked ?audience) (formulaic closed-refusal) (formulaic answer-refusal)))

; (refused-before ?asked ?audience) - @self refused, in the talk he is in, a question that asked what
; ?asked asks of one of those ?audience reaches.
(define-func refused-before (?asked ?audience)
  (bind @false ?refused)
  (bind ?asked.target ?question)
  (bind (what-talk @self) ?talk)
  (bind (hearers-of ?audience) ?hearers)
  (if (substantial ?talk)
      (then (for-each ?line (bb-public-read-keys ?talk bbk-line)
              (if (and (is-belief ?line) (eq ?line.subject @self)
                       (or (holds-item ?hearers ?line.auxiliary) (eq ?line.auxiliary ?talk))
                       (matches ?line.target (formulaic question-refusal ?..)))
                  (then
                    (bind (replied-to ?line.target) ?before)
                    (if (and (is-belief ?before) (neq ?before ?asked) (matches ?before.target ?question))
                        (then (bind @true ?refused) (break))))))))
  ?refused)

; (innocent-explanations ?costly ?audience) - the acts @self could say explain away a thing of his the
; beliefs ?costly tie him by, each ended before the crime it is kept for, or completes a link to toward
; those ?audience reaches (crime-behind, funcs/links.mc; excuse-lies, funcs/lies.mc): "it went missing a
; week ago", "I lent it to him", "I left it in the boat".
(define-func innocent-explanations (?costly ?audience)
  (bind [] ?excuses)
  (for-each ?belief ?costly
    (bind (crime-behind ?belief ?audience) ?crime)
    (if (substantial ?crime)
        (then (for-each ?owned (every <owns @self ?>:@o)
                (if (or (eq ?owned.target ?belief.subject) (eq ?owned.target ?belief.target))
                    (then (bind (concat ?excuses (excuse-lies ?owned.target (start-time ?crime))) ?excuses)))))))
  ?excuses)

; (opportunity-explanations ?costly ?listener) - the lines' contents @self could say explain away his presence at the
; spot of a crime the beliefs ?costly are kept for, in its hour, when ?listener holds it (link-opportunity,
; funcs/links.mc) or someone ?listener may ask saw him there (seen-at-crime): that what ?listener holds of him there was at another time, k-elsewhen-days earlier
; ("On the cove path, aye, but Saturday": the time said, then what he did there), and that a habit of
; his takes him there in that part of the day - the habit the link discounts. Each a list of the line's
; sentences; what ?listener holds with no time of its own cannot be moved to another. From an innocent
; man the same line is the truth.
(define-func opportunity-explanations (?costly ?listener)
  (bind [] ?excuses)
  (bind [] ?crimes)
  (for-each ?belief ?costly
    (bind (crime-root ?belief) ?crime)
    (if (and (substantial ?crime) (not (holds-item ?crimes ?crime))
             (or (link-opportunity ?listener ?crime) (seen-at-crime ?crime ?listener)))
        (then
          (bind (concat ?crimes ?crime) ?crimes)
          (bind (place-of ?crime) ?place)
          (bind (seconds k-elsewhen-days d) ?shift)
          (bind (interval (start-time ?crime) (end-time ?crime)) ?when)
          (for-each ?seen (knows-every ?listener {@self ? ? /(at ?place) /(during (crime-span ?crime)) /maybe-during})
            (if (and (neq (start-time ?seen) ?) (neq (end-time ?seen) ?))
                (then
                  (bind ?seen.label ?label)
                  (bind ?seen.target ?target)
                  (bind ?seen.auxiliary ?auxiliary)
                  (bind (- (start-time ?seen) ?shift) ?start)
                  (bind (- (end-time ?seen) ?shift) ?end)
                  (bind (interval ?start ?end) ?then)
                  (bind (concat ?excuses [[?then {@self ?label ?target ?auxiliary /(at ?place) /(i ?start ?end)}]]) ?excuses))))
          (for-each-row day-parts /(part ?band)
            (if (part-during ?band ?when)
                (then (bind (concat ?excuses [[{@self frequent ?place ?band}]]) ?excuses)))))))
  ?excuses)

(define-const k-elsewhen-days 1)

; (seen-at-crime ?crime ?listener) - someone besides @self, ?listener and the crime ?crime's victim saw
; @self at its spot in its hour, as @self holds them there then (seen-by): a witness ?listener may ask.
(define-func seen-at-crime (?crime ?listener)
  (bind (place-of ?crime) ?place)
  (bind (crime-span ?crime) ?span)
  (bind @false ?seen)
  (if (is-object ?place)
      (then (for-each ?there (every <at ? ?place ?span /(limit k-memories-weighed)>:@o)
              (bind ?there.subject ?witness)
              (if (and (is-object ?witness) (neq ?witness @self) (neq ?witness ?listener) (neq ?witness ?crime.target)
                       (not (empty (placed-at (seen-by ?witness @self ?span) ?place))))
                  (then (bind @true ?seen) (break))))))
  ?seen)

; (refusal-rapport ?audience) - the rapport refusing those ?audience reaches costs @self: the warmth
; lost toward the closest of them, by how close he is (closeness-share), weighed by his compassion and
; withdrawal.
(define-func refusal-rapport (?audience)
  (any /most-substantial {@self compassion ?compassion=0.5})
  (any /most-substantial {@self withdrawal ?withdrawal=0.5})
  (bind 0.0 ?close)
  (for-each ?listener (hearers-of ?audience)
    (bind (max ?close (closeness-share ?listener)) ?close))
  (* k-refusal-rapport ?close (/ (+ ?compassion ?withdrawal) 2.0)))

; (closeness-share ?person) - how close @self feels to ?person, from nothing to 1: the stronger of his
; care for him and his liking of him, a love or an adoration whole, cherishing or liking half; nothing
; for one he feels neither for.
(define-func closeness-share (?person)
  (/ (max 0.0 (max (stance-band ?person care) (stance-band ?person warmth))) k-strong-band))

(define-const k-strong-band 2.0)

; (refusal-suspects ?costly ?audience) - the suspicion of the act itself refusing to tell the beliefs
; ?costly raises: a share of the whole penalty of the crime one of them is kept for, or bears out a link
; to toward those ?audience reaches (crime-behind, funcs/links.mc), the gravest; nothing when none is.
(define-func refusal-suspects (?costly ?audience)
  (bind 0.0 ?penalty)
  (for-each ?belief ?costly
    (bind (crime-behind ?belief ?audience) ?crime)
    (if (substantial ?crime) (then (bind (max ?penalty (crime-penalty ?crime)) ?penalty))))
  (* k-refusal-suspects ?penalty))

; (refused-with-reason ?costly ?audience) - the refusal that gives its reason, when what decides it is
; a norm both men hold: what the beliefs ?costly break before those ?audience reaches outweighing what
; they bring on @self - "it is not fit to speak of" (decorum), "I'll not blacken a name" (the dead).
; @nothing when the cost is his own: a guilty man does not say why.
(define-func refused-with-reason (?costly ?audience)
  (bind 0.0 ?secret)
  (bind 0.0 ?improper)
  (bind 0.0 ?dead)
  (for-each ?belief ?costly
    (for-each ?listener (hearers-of ?audience)
      (bind (max ?secret (secret-cost ?belief ?listener)) ?secret)
      (bind (max ?improper (indecorum-cost ?belief ?listener ?audience)) ?improper))
    (bind (max ?dead (ill-of-dead-cost ?belief)) ?dead))
  (cond (case (and (> ?dead ?secret) (>= ?dead ?improper)) (formulaic speak-ill-of-dead-refusal))
        (case (> ?improper ?secret) (formulaic decorum-refusal))
        (else @nothing)))

; (rebuff-cost ?costly ?audience ?refusal ?sober) - what denying that he may ask costs @self, the
; refusal's suspicion ?refusal moved by the rebuff's terms: the warmth lost toward the man whose regard
; he needs most (compassion, withdrawal), less as the question is improper; the pressing a refusal
; invites, saved; the suspicion, down when the matter is improper (indignation is believed); his
; affront vented (aggressive-tilt, assertiveness), the more drink frees it; and its rudeness
; (politeness, decorum), the less drink restrains it.
(define-func rebuff-cost (?costly ?audience ?refusal ?sober)
  (any /most-substantial {@self compassion ?compassion=0.5})
  (any /most-substantial {@self withdrawal ?withdrawal=0.5})
  (any /most-substantial {@self aggressive-tilt ?tilt=0.5})
  (any /most-substantial {@self assertiveness ?assertiveness=0.5})
  (any /most-substantial {@self politeness ?politeness=0.5})
  (any /most-substantial {@self decorum ?decorum=0.5})
  (bind @false ?improper)
  (for-each ?belief ?costly
    (if (has-flag ?belief indecorous-telling) (then (bind @true ?improper) (break))))
  (bind 0.0 ?regard)
  (bind 0.0 ?affront)
  (for-each ?listener (hearers-of ?audience)
    (bind (max ?regard (clamp (stance-band ?listener esteem) 0.0 1.0)) ?regard)
    (bind (max ?affront (clamp (- 0.0 (stance-band ?listener warmth)) 0.0 1.0)) ?affront))
  (bind (flip ?improper 1.0 ?affront) ?affront)
  (bind (* k-rebuff-warmth ?regard (- 1.0 (flip ?improper k-improper-license 0.0)) (/ (+ ?compassion ?withdrawal) 2.0)) ?warmth)
  (bind (* ?refusal (flip ?improper k-indignation-believed 1.0)) ?suspicion)
  (bind (* k-rebuff-expression ?affront (/ (+ ?tilt ?assertiveness) 2.0) (- 2.0 ?sober)) ?expression)
  (bind (* k-rebuff-rudeness (/ (+ ?politeness ?decorum) 2.0) ?sober) ?rudeness)
  (- (+ ?warmth ?suspicion ?rudeness) (+ ?expression k-pressed-again)))

; (ignorance-suspicion ?draft ?refusal) - what saying he does not know raises: as much as refusing
; when what he is asked is his own, which no man forgets (?refusal), else nothing.
(define-func ignorance-suspicion (?draft ?refusal)
  (bind @false ?own)
  (for-each ?content-relation (said-content-relations ?draft)
    (if (eq ?content-relation.subject @self) (then (bind @true ?own) (break))))
  (flip ?own ?refusal 0.0))

; (drink-noise ?asked) - what drink past staggering adds to the cost of every lie @self might tell in
; answer to ?asked: a draw from the rules' rng, up to k-drink-noise either way as he is drunker past
; staggering, latched on the question so he weighs it the same way however often he weighs it; nothing
; sober, nor for a line nobody asked for.
(define-func drink-noise (?asked)
  (any /most-substantial {@self intoxication ?intoxication=0.0})
  (bind (clamp (/ (- ?intoxication k-staggering-intoxication) (- 1.0 k-staggering-intoxication)) 0.0 1.0) ?past)
  (bind 0.0 ?noise)
  (if (and (> ?past 0.0) (is-belief ?asked))
      (then
        (bind (bb-read ?asked bbk-drink-noise) ?latched)
        (if (unsubstantial ?latched)
            (then
              (bind (- (/ (* /float 1.0 (random-int 0 (* 2 k-drink-noise-grain))) (* /float 1.0 k-drink-noise-grain)) 1.0) ?latched)
              (bb-write ?asked bbk-drink-noise ?latched)))
        (bind (* k-drink-noise ?past ?latched) ?noise)))
  ?noise)

; (sober-share) - how much of what lies ahead still weighs with @self: all of it sober, less as drink
; narrows him to the moment (intoxication).
(define-func sober-share ()
  (any /most-substantial {@self intoxication ?intoxication=0.0})
  (- 1.0 (clamp ?intoxication 0.0 1.0)))

; (said-yes ?line) - the line ?line answers yes.
(define-func said-yes (?line)
  (or (matches ?line (msg @true)) (matches ?line (msg @likely))))

; (said-some ?line) - the line ?line says something: not nothing, and not only nothing.
(define-func said-some (?line)
  (not (matches ?line (msg @nothing))))

; (whereabouts-said ?line) - the content relation ?line says that puts someone at a place, a bare place answering
; "where was he": {him @unknown @unknown /(at <place>)}; @nothing when it says none.
(define-func whereabouts-said (?line)
  (bind @nothing ?where)
  (for-each ?content-relation (said-content-relations ?line)
    (if (and (unknown ?content-relation.label) (substantial (place-of ?content-relation)))
        (then (bind ?content-relation ?where) (break))))
  ?where)

; (whereabouts-moved ?line ?where ?place) - ?line, which puts someone at a place (whereabouts-said:
; ?where), putting him at ?place instead: a bare place answering "where was he" said as the bare
; place, a whole content relation ("I was on the cove path then") as the same content relation at ?place.
(define-func whereabouts-moved (?line ?where ?place)
  (bind ?where.subject ?subject)
  (bind ?where.label ?label)
  (bind ?where.target ?target)
  (bind ?where.auxiliary ?auxiliary)
  (bind (start-time ?where) ?start)
  (bind (end-time ?where) ?end)
  (msg-keeping ?line (flip (whole-facts ?line) [{?subject ?label ?target ?auxiliary /(at ?place) /(i ?start ?end)}] [?place])))

; (shaded-line ?line ?costly) - ?line with each stance or bond it says of the beliefs ?costly shaded:
; the stance stepped toward nothing, the bond to an acquaintance (shade-stance); @nothing when it says
; none.
(define-func shaded-line (?line ?costly)
  (bind [] ?said)
  (bind @false ?shaded)
  (for-each ?item (msg-sentences /whole ?line)
    (bind @false ?costs)
    (if (is-content-relation ?item)
        (then (for-each ?belief (beliefs-saying ?item)
                (if (holds-item ?costly ?belief) (then (bind @true ?costs) (break))))))
    (bind (cond (case ?costs (shade-stance ?item @false)) (else @nothing)) ?shade)
    (cond (case (substantial ?shade) (bind @true ?shaded) (bind (concat ?said ?shade) ?said))
          (else (bind (concat ?said ?item) ?said))))
  (flip ?shaded (msg-keeping ?line ?said) @nothing))
