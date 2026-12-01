; ----------------------------------------------------------------------------
; utterance.mc - THE VET (Merlin docs/plans/deception_plan.md, "Choosing what to say", "The answer",
; "Recording the lie"): every line @self says or writes is drafted by what he wants and passes
; (formulate-utterance ?draft ?listener) on its way. A draft that tells ?listener nothing that costs him
; is said as drafted; one that does is weighed against what he could say instead - the refusal, the
; rewordings a lie is made of (funcs/lies.mc), or, for a line nobody asked for, saying nothing - by what
; each costs him: E what ?listener knowing a belief brings on him, R the relief of telling, L the lie's
; own cost, p the chance it is caught, S what refusing raises. The chosen line is then voiced: how he
; names its men and describes its men and places as he speaks to ?listener (with-name-forms;
; with-descriptions, funcs/describe.mc), registered and regarded (voice-line, rules/drivers/say-driver.mc).
; It reads no want: what he wants prices the proposals at selection.
; ----------------------------------------------------------------------------

; The lie's own cost, at its most: a man of every scruple (compassion and politeness, no
; machiavellianism or psychopathy).
(define-const k-lie-distaste 60.0)
; What lying to a man he warms to adds to it, at the warmest.
(define-const k-lie-warmth 40.0)
; What being known a liar costs him, on top of what the lie hid.
(define-const k-known-liar 150.0)
; The chance a false claim is put to someone who can contradict it: someone he holds was there,
; anyone else.
(define-const k-asked-in-matter 0.5)
(define-const k-asked-anyone 0.1)
; What refusing to answer raises: suspicion, toward an officer of the law and toward anyone else.
(define-const k-refusal-suspicion-law 300.0)
(define-const k-refusal-suspicion 20.0)
; What refusing a man costs in rapport, at the closest (Marcus 2026-12-01): "I'd rather not say" to a
; close friend stings.
(define-const k-refusal-rapport 150.0)
; The share of a crime's whole penalty refusing to speak of it raises: the listener's suspicion of the
; act itself, since refusing invites the question of what is hidden (Marcus 2026-12-01).
(define-const k-refusal-suspects 0.3)
; What a line nobody asked for is worth to say, for each thing it tells.
(define-const k-told-item-worth 30.0)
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

; (formulate-utterance ?draft ?listener) - [<line> <cost> <lies>]: the line @self says for the draft
; ?draft to ?listener (a man, a talk, or @nothing for nobody in particular), voiced as he says it, or
; @nothing when he had better say nothing; what saying it costs him; and the beliefs it lies about.
(define-func formulate-utterance (?draft ?listener)
  (bind (vetted-choice ?draft ?listener) ?choice)
  (bind (nth 0 ?choice) ?chosen)
  (bind (cond (case (substantial ?chosen) (voice-line (with-descriptions (with-name-forms ?chosen) ?listener) ?listener))
              (else @nothing))
        ?line)
  [?line (nth 1 ?choice) (nth 2 ?choice)])

; (with-name-forms ?draft) - ?draft carrying how @self names each man it names, in its name-forms rider:
; the man, his term of reference (term-of-reference, funcs/address.mc), and the word said after a title
; (name-after-title), @nothing when the term is no title.
(define-func with-name-forms (?draft)
  (bind [] ?forms)
  (for-each ?person (said-persons ?draft)
    (bind (term-of-reference ?person) ?term)
    (bind (cond (case (is-kind ?term) (name-after-title ?person ?term)) (else @nothing)) ?after)
    (bind (concat ?forms [[?person ?term ?after]]) ?forms))
  (cond (case (empty ?forms) ?draft)
        (else (set-msg-rider ?draft name-forms ?forms))))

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
; belief kept for a crime: nobody tells anyone of a criminal act, however he trusts him (Marcus
; 2026-12-01); a confession is its own path.
(define-func best-utterance (?draft ?listener ?costly)
  (bind (sober-share) ?sober)
  (bind 0.0 ?exposure)
  (bind 0.0 ?relief)
  (for-each ?belief ?costly
    (bind (+ ?exposure (* ?sober (disclosure-cost ?belief ?listener))) ?exposure)
    (bind (+ ?relief (relief ?belief ?listener)) ?relief))
  (bind (replied-to ?draft) ?asked)
  (bind (+ (* ?sober (lie-cost ?listener)) (drink-noise ?asked)) ?lie)
  (bind [?draft (- ?exposure ?relief) []] ?truth)
  (bind (crime-kept-in ?costly) ?unsayable)
  (bind (omit-lie ?draft ?costly) ?omitted)
  (cond
    (case (is-belief ?asked)
      (bind (+ (* ?sober (refusal-cost ?listener)) (refusal-rapport ?listener) (refusal-suspects ?costly)) ?refusal)
      (bind [(as-reply-to (formulaic [] refusal answer) ?asked) ?refusal []] ?best)
      (if (not ?unsayable) (then (bind (better ?best ?truth) ?best)))
      (bind (refused-with-reason ?costly ?listener) ?reasoned)
      (if (substantial ?reasoned)
          (then (bind (better ?best [(as-reply-to ?reasoned ?asked) (* k-norm-reason-suspicion ?refusal) []]) ?best)))
      (bind (better ?best [(as-reply-to (formulaic [] rebuff answer) ?asked) (rebuff-cost ?costly ?listener ?refusal ?sober) []])
            ?best)
      (bind (better ?best [(ignorance-lie ?draft) (+ ?lie (ignorance-suspicion ?draft ?refusal)) ?costly]) ?best)
      (if (said-yes ?draft)
          (then (bind (better ?best (scored-lie (deny-lie ?draft) ?listener ?lie ?exposure ?costly)) ?best)))
      (bind (whereabouts-said ?draft) ?where)
      (if (is-clause ?where)
          (then (for-each ?elsewhere (elsewhere-lies ?where.subject (what-interval ?where))
                  (bind (better ?best (scored-lie (msg-keeping ?draft [?elsewhere]) ?listener ?lie ?exposure ?costly)) ?best))))
      (bind (shaded-line ?draft ?costly) ?shaded)
      (if (substantial ?shaded)
          (then (bind (better ?best (scored-lie ?shaded ?listener ?lie ?exposure ?costly)) ?best)))
      (if (said-some ?omitted)
          (then (bind (better ?best [?omitted ?lie ?costly]) ?best))))
    (else
      (bind (* /float k-told-item-worth (count (msg-sentences ?omitted))) ?worth)
      (bind [@nothing ?worth []] ?best)
      (if (not ?unsayable) (then (bind (better ?best ?truth) ?best)))
      (if (said-some ?omitted)
          (then (bind (better ?best [?omitted (- ?lie ?worth) ?costly]) ?best)))))
  ?best)

; (better ?held ?other) - of two [<line> <cost> <lies>], the one that costs less, ?held on a tie.
(define-func better (?held ?other)
  (flip (< (nth 1 ?other) (nth 1 ?held)) ?other ?held))

; (scored-lie ?line ?listener ?lie ?exposure ?costly) - [?line <cost> ?costly]: what saying the false
; ?line costs @self - the lie's own cost ?lie, and, as likely as any false claim it makes is caught,
; what it hid ?exposure and being known a liar.
(define-func scored-lie (?line ?listener ?lie ?exposure ?costly)
  (bind 0.0 ?caught)
  (for-each ?claim (said-clauses ?line)
    (bind (max ?caught (caught-chance ?claim ?listener)) ?caught))
  [?line (+ ?lie (* ?caught (+ ?exposure k-known-liar))) ?costly])

; (caught-chance ?claim ?audience) - the chance the claim ?claim is found false: certain when a man it
; is said to can contradict it, likely when someone @self holds was there then can, else slight.
(define-func caught-chance (?claim ?audience)
  (bind (hearers-of ?audience) ?hearers)
  (bind @false ?told-false)
  (for-each ?listener ?hearers
    (if (contradicted ?claim ?listener) (then (bind @true ?told-false) (break))))
  (cond (case ?told-false 1.0)
        (case (contradicted-there ?claim ?hearers) k-asked-in-matter)
        (else k-asked-anyone)))

; (contradicted-there ?claim ?hearers) - someone besides @self and the men ?hearers whom @self holds at
; the claim's place in its time could contradict it.
(define-func contradicted-there (?claim ?hearers)
  (bind @false ?there)
  (if (is-object (place-of ?claim))
      (then
        (bind (place-of ?claim) ?place)
        (bind (what-interval ?claim) ?when)
        (for-each ?held (every {? ? ? /at ?place /during ?when})
          (bind ?held.subject ?other)
          (if (and (is-object ?other) (neq ?other @self) (not (holds-item ?hearers ?other)) (contradicted ?claim ?other))
              (then (bind @true ?there) (break))))))
  ?there)

; (lie-cost ?audience) - what lying to those ?audience reaches costs @self himself: his scruple -
; compassion and politeness raise it, machiavellianism and psychopathy lower it - and his warmth toward
; the one of them he warms to most.
(define-func lie-cost (?audience)
  (any {@self compassion ?compassion=0.5})
  (any {@self politeness ?politeness=0.5})
  (any {@self machiavellianism ?machiavellianism=0.5})
  (any {@self psychopathy ?psychopathy=0.5})
  (bind (/ (+ ?compassion ?politeness (- 1.0 ?machiavellianism) (- 1.0 ?psychopathy)) 4.0) ?scruple)
  (bind 0.0 ?warmth)
  (for-each ?listener (hearers-of ?audience)
    (bind (max ?warmth (clamp (stance-band ?listener warmth) 0.0 1.0)) ?warmth))
  (+ (* k-lie-distaste ?scruple) (* k-lie-warmth ?warmth)))

; (refusal-cost ?audience) - the suspicion refusing those ?audience reaches an answer raises: more when
; an officer of the law is among them.
(define-func refusal-cost (?audience)
  (bind k-refusal-suspicion ?suspicion)
  (for-each ?listener (hearers-of ?audience)
    (if (law-officer ?listener) (then (bind k-refusal-suspicion-law ?suspicion) (break))))
  ?suspicion)

; (refusal-rapport ?audience) - the rapport refusing those ?audience reaches costs @self: the warmth
; lost toward the closest of them, by how close he is (closeness-share), weighed by his compassion and
; withdrawal.
(define-func refusal-rapport (?audience)
  (any {@self compassion ?compassion=0.5})
  (any {@self withdrawal ?withdrawal=0.5})
  (bind 0.0 ?close)
  (for-each ?listener (hearers-of ?audience)
    (bind (max ?close (closeness-share ?listener)) ?close))
  (* k-refusal-rapport ?close (/ (+ ?compassion ?withdrawal) 2.0)))

; (closeness-share ?person) - how close @self is to ?person, from nothing (no bond) to 1 (intimate):
; the deepest rung of the bond ladder he holds toward him.
(define-func closeness-share (?person)
  (cond (case (closeness ?person intimate-closeness+) 1.0)
        (case (closeness ?person close-friend-closeness+) 0.75)
        (case (closeness ?person friend-closeness+) 0.5)
        (case (closeness ?person acquaintance-closeness+) 0.25)
        (else 0.0)))

; (refusal-suspects ?costly) - the suspicion of the act itself refusing to tell the beliefs ?costly
; raises: a share of the whole penalty of the crime one of them is kept for, the gravest; nothing when
; none is kept for a crime.
(define-func refusal-suspects (?costly)
  (bind 0.0 ?penalty)
  (for-each ?belief ?costly
    (bind (crime-root ?belief) ?crime)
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
  (cond (case (and (> ?dead ?secret) (>= ?dead ?improper)) (formulaic [] refusal speak_ill_of_dead))
        (case (> ?improper ?secret) (formulaic [] refusal decorum))
        (else @nothing)))

; (rebuff-cost ?costly ?audience ?refusal ?sober) - what denying that he may ask costs @self, the
; refusal's suspicion ?refusal moved by the rebuff's terms: the warmth lost toward the man whose regard
; he needs most (compassion, withdrawal), less as the question is improper; the pressing a refusal
; invites, saved; the suspicion, down when the matter is improper (indignation is believed); his
; affront vented (aggressive-tilt, assertiveness), the more drink frees it; and its rudeness
; (politeness, decorum), the less drink restrains it.
(define-func rebuff-cost (?costly ?audience ?refusal ?sober)
  (any {@self compassion ?compassion=0.5})
  (any {@self withdrawal ?withdrawal=0.5})
  (any {@self aggressive-tilt ?tilt=0.5})
  (any {@self assertiveness ?assertiveness=0.5})
  (any {@self politeness ?politeness=0.5})
  (any {@self decorum ?decorum=0.5})
  (bind @false ?improper)
  (for-each ?belief ?costly
    (if (telling ?belief [k indecorous-telling]) (then (bind @true ?improper) (break))))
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
  (for-each ?clause (said-clauses ?draft)
    (if (eq ?clause.subject @self) (then (bind @true ?own) (break))))
  (flip ?own ?refusal 0.0))

; (drink-noise ?asked) - what drink past staggering adds to the cost of every lie @self might tell in
; answer to ?asked: a draw from the rules' rng, up to k-drink-noise either way as he is drunker past
; staggering, latched on the question so he weighs it the same way however often he weighs it; nothing
; sober, nor for a line nobody asked for.
(define-func drink-noise (?asked)
  (any {@self intoxication ?intoxication=0.0})
  (bind (clamp (/ (- ?intoxication k-staggering-intoxication) (- 1.0 k-staggering-intoxication)) 0.0 1.0) ?past)
  (bind 0.0 ?noise)
  (if (and (> ?past 0.0) (is-belief ?asked))
      (then
        (bind (bb-read ?asked drink-noise) ?latched)
        (if (unsubstantial ?latched)
            (then
              (bind (- (/ (* /float 1.0 (random-int 0 (* 2 k-drink-noise-grain))) (* /float 1.0 k-drink-noise-grain)) 1.0) ?latched)
              (bb-write ?asked drink-noise ?latched)))
        (bind (* k-drink-noise ?past ?latched) ?noise)))
  ?noise)

; (sober-share) - how much of what lies ahead still weighs with @self: all of it sober, less as drink
; narrows him to the moment (intoxication).
(define-func sober-share ()
  (any {@self intoxication ?intoxication=0.0})
  (- 1.0 (clamp ?intoxication 0.0 1.0)))

; (said-yes ?line) - the line ?line answers yes.
(define-func said-yes (?line)
  (or (matches ?line (msg ? @true)) (matches ?line (msg ? @likely))))

; (said-some ?line) - the line ?line says something: not nothing, and not only nothing.
(define-func said-some (?line)
  (not (matches ?line (msg ? @nothing))))

; (whereabouts-said ?line) - the clause ?line says that puts someone at a place, a bare place answering
; "where was he": {him @unknown @unknown /at <place>}; @nothing when it says none.
(define-func whereabouts-said (?line)
  (bind @nothing ?where)
  (for-each ?clause (said-clauses ?line)
    (if (and (unknown ?clause.label) (substantial (place-of ?clause)))
        (then (bind ?clause ?where) (break))))
  ?where)

; (shaded-line ?line ?costly) - ?line with each stance or bond it says of the beliefs ?costly shaded:
; the stance stepped toward nothing, the bond to an acquaintance (shade-stance); @nothing when it says
; none.
(define-func shaded-line (?line ?costly)
  (bind [] ?said)
  (bind @false ?shaded)
  (for-each ?item (msg-sentences ?line)
    (bind (cond (case (and (is-belief ?item) (holds-item ?costly ?item)) (shade-stance ?item @false)) (else @nothing)) ?shade)
    (cond (case (substantial ?shade) (bind @true ?shaded) (bind (concat ?said ?shade) ?said))
          (else (bind (concat ?said ?item) ?said))))
  (flip ?shaded (msg-keeping ?line ?said) @nothing))
