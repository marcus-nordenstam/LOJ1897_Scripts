; ----------------------------------------------------------------------------
; lies.mc - what a line says that a man believes, what it costs him to say, whether a listener could
; contradict it, and the rewordings a lie is made of (Merlin docs/plans/deception_plan.md, "The answer",
; "Keeping the stories straight", "What a listener knows"). The vet (formulate-utterance,
; funcs/utterance.mc) weighs them; nothing here chooses.
; ----------------------------------------------------------------------------

; ---------------------------------------------------------------- what a line says, believed

; (beliefs-saying ?content-relation) - every belief of @self's that says ?content-relation, a thing said - itself when it is a
; belief, else what a search of it finds (as-search: a field it holds @unknown any value) - at any
; probability of its sign.
(define-func beliefs-saying (?content-relation)
  (cond (case (is-belief ?content-relation) [?content-relation])
        (else
          (bind (says-so ?content-relation) ?so)
          (bind [] ?saying)
          (for-each ?belief (every (as-search ?content-relation))
            (if (eq (says-so ?belief) ?so) (then (bind (concat ?saying ?belief) ?saying))))
          ?saying)))

; (said-beliefs ?line) - the beliefs of @self's the line ?line says: for each content relation it says, every belief
; of his saying it (beliefs-saying); a bare value is read against the question its /reply-to names.
(define-func said-beliefs (?line)
  (bind [] ?said)
  (for-each ?content-relation (said-content-relations ?line)
    (bind (concat ?said (beliefs-saying ?content-relation)) ?said))
  ?said)

; (certainty-rank ?certainty) - how sure the belief certainty ?certainty is, as a number: @maybe 0,
; @likely 1, @true 2.
(define-func certainty-rank (?certainty)
  (cond (case (= ?certainty @true) 2)
        (case (= ?certainty @likely) 1)
        (else 0)))

; (answer-certainty ?line ?qs ?asker) - how sure @self is of the reply ?line to ?asker's question ?qs:
; each content relation it says as sure as the surest belief of his that says it, the line as its least sure
; content relation; @true when it says no belief of his.
(define-func answer-certainty (?line ?qs ?asker)
  (bind @true ?certainty)
  (for-each ?content-relation (said-content-relations ?line ?qs ?asker)
    (bind @nothing ?surest)
    (for-each ?belief (beliefs-saying ?content-relation)
      (bind (belief-certainty ?belief) ?sure)
      (if (or (unsubstantial ?surest) (> (certainty-rank ?sure) (certainty-rank ?surest))) (then (bind ?sure ?surest))))
    (if (and (substantial ?surest) (< (certainty-rank ?surest) (certainty-rank ?certainty))) (then (bind ?surest ?certainty))))
  ?certainty)

; (holds-item ?list ?item) - ?item is an item of the list ?list.
(define-func holds-item (?list ?item)
  (bind @false ?held)
  (for-each ?each ?list
    (if (eq ?each ?item) (then (bind @true ?held) (break))))
  ?held)

; ---------------------------------------------------------------- what saying it costs

; (hearers-of ?audience) - the men a line @self says to ?audience - a man, a talk, or nobody in
; particular - reaches, himself left out.
(define-func hearers-of (?audience)
  (bind [] ?hearers)
  (for-each ?person (reached-by ?audience)
    (if (and (is-object ?person) (neq ?person @self)) (then (bind (concat ?hearers ?person) ?hearers))))
  ?hearers)

; (told-already ?belief ?listener) - @self takes ?listener to know ?belief already: telling him it again
; brings nothing new on him.
(define-func told-already (?belief ?listener)
  (bind (knows ?listener (as-content-relation ?belief)) ?known)
  (and (neq ?known @unknown) (neq ?known @false)))

; (disclosure-cost ?belief ?audience) - what it costs @self that those ?audience reaches believe
; ?belief, the costliest of them: its secret's cost (secret-cost) and the norms telling it breaks
; (norm-cost), nothing toward a man who knows it already; and, said even to a man who claims it, the
; link to a crime of his it bears out (link-share, funcs/links.mc): a claim conceded is a link
; established.
(define-func disclosure-cost (?belief ?audience)
  (bind 0.0 ?cost)
  (for-each ?listener (hearers-of ?audience)
    (bind (flip (told-already ?belief ?listener) 0.0 (+ (secret-cost ?belief ?listener) (norm-cost ?belief ?listener ?audience)))
          ?told)
    (bind (max ?cost (+ ?told (link-share ?belief ?listener))) ?cost))
  ?cost)

; (secret-cost ?belief ?listener) - what ?listener knowing ?belief brings on @self: what exposure brings
; for the crime it is kept for (exposure-cost) and the shame of it reaching those it is kept from
; (shame-cost, funcs/secrets.mc).
(define-func secret-cost (?belief ?listener)
  (+ (exposure-cost ?belief ?listener) (shame-cost ?belief ?listener)))

; (norm-cost ?belief ?listener ?audience) - what saying ?belief breaks and risks: decorum
; (indecorum-cost), the respect owed the dead (ill-of-dead-cost), and a risky thing told to a man not
; trusted (telling-risk). What telling it earns is told-worth's.
(define-func norm-cost (?belief ?listener ?audience)
  (+ (indecorum-cost ?belief ?listener ?audience) (ill-of-dead-cost ?belief) (telling-risk ?belief ?listener)))

; (costly-said ?draft ?listener) - the beliefs the line ?draft says that cost @self anything to tell
; ?listener (disclosure-cost), and every one kept for a crime, which the vet always weighs (crime-kept);
; empty when it costs nothing, the vet's fast path.
(define-func costly-said (?draft ?listener)
  (bind [] ?costly)
  (for-each ?belief (said-beliefs ?draft)
    (if (or (crime-kept ?belief) (> (disclosure-cost ?belief ?listener) 0.0))
        (then (bind (concat ?costly ?belief) ?costly))))
  ?costly)

; ---------------------------------------------------------------- whether it would be caught

; (apart-places ?here ?there) - ?here and ?there are two places no one is at at once: neither is the
; other, nor in the same building.
(define-func apart-places (?here ?there)
  (bind (spatial ?here building) ?building)
  (and (is-object ?here) (is-object ?there) (neq ?here ?there)
       (or (unsubstantial ?building) (neq ?building (spatial ?there building)))))

; (placed-at ?held ?place) - the beliefs or content relations of ?held placed at ?place; all of them when ?place
; is no place.
(define-func placed-at (?held ?place)
  (bind [] ?at)
  (for-each ?each ?held
    (if (or (not (is-object ?place)) (eq (place-of ?each) ?place)) (then (bind (concat ?at ?each) ?at))))
  ?at)

; (placed-apart ?held ?place) - the beliefs or content relations of ?held that, saying they are so, are placed
; apart from ?place (apart-places).
(define-func placed-apart (?held ?place)
  (bind [] ?apart)
  (for-each ?each ?held
    (if (and (says-so ?each) (apart-places ?place (place-of ?each))) (then (bind (concat ?apart ?each) ?apart))))
  ?apart)

; (held-only-as ?claim ?held) - nothing of ?held but ?claim itself: the claim, adopted as he heard it,
; is no memory of his that bears it out. A claim he did not adopt (a told act of his own) is none of ?held.
(define-func held-only-as (?claim ?held)
  (bind (is-belief ?claim) ?adopted)
  (bind @true ?only)
  (for-each ?each ?held
    (if (or (not ?adopted) (neq ?each ?claim)) (then (bind @false ?only) (break))))
  ?only)

; How many of his memories a test of a claim weighs at most: enough to settle it, never his whole life.
(define-const k-memories-weighed 16)

; (contradicting ?claim ?who) - what @self holds, of ?who when ?who is a man (the facts he takes ?who
; to know, knows-every) else of himself (his beliefs), that says the claim ?claim is false: the beliefs
; or content relations of one ground, empty both when it confirms the claim and when it says nothing of it.
; (contradicted ?claim ?who) is whether any does. A field the claim
; holds @unknown ("he was at the Lion", doing what nobody said) is any value. Four grounds:
;   the claim held the other way round, at its time;
;   HIS OWN ACTS (Marcus 2026-12-10): an act of his own he remembers none of, at a time he remembers
;   living through - "you killed Walter Pike" to a man who found him (own-acts-against);
;   one man in one place at a time: its subject held at a place apart from the claim's then, and at
;   the claim's place never then - a claim of no time ("on the cove path") is false when he was never
;   there, and only then;
;   COPRESENCE (Marcus 2026-12-01): a man there then would have seen him - ?who held at the claim's
;   place then, or @self there then holding nothing of its subject there; a claim that says no time
;   it began, before the line and no more, has no then for anyone to have been there at. What ?who
;   saw so is what he knows of where its subject was (seen-by).
(define-func contradicting (?claim ?who)
  (bind ?claim.subject ?subject)
  (bind (eq ?claim.label be) ?whereabouts)
  (bind (flip ?whereabouts ? ?claim.label) ?label)
  (bind (flip (or ?whereabouts (unknown ?claim.target)) ? ?claim.target) ?target)
  (bind (flip (or ?whereabouts (unknown ?claim.auxiliary)) ? ?claim.auxiliary) ?auxiliary)
  (bind (flip (is-object (place-of ?claim)) (place-of ?claim) @nothing) ?place)
  (bind (what-interval ?claim) ?when)
  (bind (says-so ?claim) ?so)
  (bind (is-object ?who) ?told)
  (bind (cond (case (and ?told ?so) (knows-every ?who {?subject ?label ?target ?auxiliary /not /(during ?when)}))
              (case ?told (knows-every ?who {?subject ?label ?target ?auxiliary /(during ?when)}))
              (case ?so (every {?subject ?label ?target ?auxiliary /not /(during ?when)} /(limit k-memories-weighed)))
              (else (every {?subject ?label ?target ?auxiliary /(during ?when)} /(limit k-memories-weighed))))
        ?denied)
  (bind (and ?so (is-object ?place) (is-object ?subject)) ?placed)
  (bind (and ?placed (not (unknown (start-time ?claim)))) ?seeable)
  (bind (flip (and ?placed ?told) (seen-by ?who ?subject ?when) []) ?seen)
  (bind (cond (case (not ?placed) @false)
              (case ?told (and (empty (knows-every ?who {?subject ? ? ? /(at ?place) /(during ?when)}))
                               (empty (placed-at ?seen ?place))))
              (else (held-only-as ?claim (every {?subject ? ? ? /(at ?place) /(during ?when)} /(limit 2)))))
        ?absent)
  (bind (cond (case (not ?absent) @false)
              (case ?told (concat (knows-every ?who {?subject ? ? ? /(during ?when)}) ?seen))
              (else (every {?subject ? ? ? /(during ?when)} /(limit k-memories-weighed))))
        ?then)
  (bind (cond (case (not ?seeable) @nothing)
              (case (or (eq ?who ?subject) (not ?told)) @nothing)
              (else (any {?who ? ? ? /(at ?place) /(during ?when)})))
        ?seer)
  (if (and ?seeable (not ?told) (neq ?subject @self) (unsubstantial (any {?subject ? ? ? /(at ?place) /(during ?when)})))
      (then (bind (any {@self ? ? ? /(at ?place) /(during ?when)}) ?seer)))
  (bind (placed-at ?denied ?place) ?against)
  (if (and (empty ?against) ?so (not ?told) (eq ?subject @self) (is-act ?claim))
      (then (bind (own-acts-against ?label ?target ?auxiliary ?when) ?against)))
  (if (and (empty ?against) ?absent) (then (bind (placed-apart ?then ?place) ?against)))
  (if (and (empty ?against) (substantial ?seer)) (then (bind [?seer] ?against)))
  ?against)

; (own-acts-against ?label ?target ?auxiliary ?when) - the acts @self lived through during ?when, the
; first he did to ?target first ("No, I found him"), when he lived through none of ?label on ?target then;
; empty when he did it, or lived through nothing then.
(define-func own-acts-against (?label ?target ?auxiliary ?when)
  (bind [] ?lived)
  (bind @nothing ?first)
  (if (unsubstantial (any {@self ?label ?target ?auxiliary /(during ?when)} (where (saw-it @o))))
      (then (bind (every {@self ? ? ? /(during ?when)} (where (and (is-act @o) (saw-it @o)))
                         /(limit k-memories-weighed))
                  ?acts)
            (for-each ?act ?acts
              (if (and (is-object ?target) (is-object ?act.target) (eq ?act.target ?target)
                       (or (unsubstantial ?first) (began-before ?act ?first)))
                  (then (bind ?act ?first))))
            (for-each ?act ?acts
              (if (or (unsubstantial ?first) (neq ?act ?first)) (then (bind (concat ?lived ?act) ?lived))))))
  (flip (substantial ?first) (concat [?first] ?lived) ?lived))

(define-func contradicted (?claim ?who)
  (not (empty (contradicting ?claim ?who))))

; (seen-by ?who ?subject ?when) - what @self holds of ?subject during ?when that ?who saw: each of it at
; a place @self holds ?who at then (COPRESENCE, Marcus 2026-12-01).
(define-func seen-by (?who ?subject ?when)
  (bind [] ?seen)
  (if (and (is-object ?who) (is-object ?subject) (neq ?who ?subject))
      (then (for-each ?there (every {?subject ? ? ? /(during ?when)} /(limit k-memories-weighed))
              (bind (place-of ?there) ?place)
              (if (and (is-object ?place) (substantial (any {?who ? ? ? /(at ?place) /(during (what-interval ?there))})))
                  (then (bind (concat ?seen ?there) ?seen))))))
  ?seen)

; ---------------------------------------------------------------- the rewordings

; (omit-lie ?line ?costly) - ?line with every item that says a belief of ?costly left out, a beat of a
; telling whole; @nothing said when nothing is left. Leaving a thing out asserts nothing false.
(define-func omit-lie (?line ?costly)
  (bind [] ?kept)
  (for-each ?item (msg-sentences /whole ?line)
    (bind @false ?costs)
    (for-each ?belief (said-beliefs (msg-keeping ?line [?item]))
      (if (holds-item ?costly ?belief) (then (bind @true ?costs) (break))))
    (if (not ?costs) (then (bind (concat ?kept ?item) ?kept))))
  (msg-keeping ?line ?kept))

; (ignorance-lie ?line) - ?line saying he does not know: "I don't know, sir."
(define-func ignorance-lie (?line)
  (msg-keeping ?line [@unknown]))

; (deny-lie ?line) - ?line denying what it says: a yes says no, any other answer nothing - the return an
; honest man who knows of none gives ("Never, sir.", "I didn't see anything.").
(define-func deny-lie (?line)
  (msg-keeping ?line (flip (or (matches ?line (msg @true)) (matches ?line (msg @likely))) [@false] [])))

; (elsewhere-lies ?subject ?when) - the places ?subject could be said to have been during ?when: each
; place his habit puts him then, and his home. His own ordinary life with one detail moved, as real lies
; are; the vet keeps the one least likely caught. What else he could say he was doing is activity-lies.
(define-func elsewhere-lies (?subject ?when)
  (bind [] ?places)
  (for-each ?habit (every {?subject /pres frequent ? ?} (where (part-during @o.auxiliary ?when)))
    (bind (concat ?places ?habit.target) ?places))
  (bind (any {?subject /pres home ?}) ?home)
  (if (substantial ?home) (then (bind (concat ?places ?home.target) ?places)))
  ?places)

; (activity-lies ?where) - the acts @self could say the subject of ?where, a content relation that puts him
; somewhere, was doing in its time instead: each activity alibi-activities names, at each place of its
; kind @self knows of, or at none. An act he never did, as caught-chance weighs it, invites the question.
(define-func activity-lies (?where)
  (bind ?where.subject ?subject)
  (bind (what-interval ?where) ?when)
  (bind @nothing ?place)
  (bind [] ?claims)
  (bind [] ?venues)
  (for-each-row alibi-activities /(act ?act) /(venue ?venue)
    (cond (case (is-kind ?venue)
                (for-each ?known (every {? address ?} (where (is-a @o.subject ?venue)) /(limit k-memories-weighed))
                  (bind (concat ?venues ?known.subject) ?venues)))
          (else (bind (concat ?claims ?act) ?claims))))
  (for-each ?place ?venues
    (for-each-row alibi-activities /(act ?act) /(venue ?venue)
      (if (and (is-kind ?venue) (is-a ?place ?venue)) (then (bind (concat ?claims ?act) ?claims)))))
  ?claims)

; (shade-stance ?belief ?reversed) - the stance or bond ?belief holds, shaded: a stance band to the same
; level of the opposite sign when ?reversed (wish-ill - "Liked him well enough"), else stepped toward
; nothing ("We had our differences"); a bond to the weakest one, an acquaintance ("To nod to"). A content relation
; of the same subject and target, @nothing when the shading says nothing.
(define-func shade-stance (?belief ?reversed)
  (bind ?belief.label ?label)
  (bind ?belief.subject ?subject)
  (bind ?belief.target ?target)
  (bind @nothing ?shaded)
  (for-each-row signal-verbs /(dim ?dim) /(neg0 ?neg0) /(neg1 ?neg1) /(pos0 ?pos0) /(pos1 ?pos1) /(pos2 ?pos2)
    (cond (case (eq ?label ?neg0) (bind (flip ?reversed ?pos0 @nothing) ?shaded) (break))
          (case (eq ?label ?neg1) (bind (flip ?reversed ?pos1 ?neg0) ?shaded) (break))
          (case (eq ?label ?pos0) (bind (flip ?reversed ?neg0 @nothing) ?shaded) (break))
          (case (eq ?label ?pos1) (bind (flip ?reversed ?neg1 ?pos0) ?shaded) (break))
          (case (eq ?label ?pos2) (bind (flip ?reversed ?neg1 ?pos1) ?shaded) (break))))
  (if (and (unsubstantial ?shaded) (neq ?label acquaintance)
           (matches ?belief {? relationship ?}))
      (then (bind acquaintance ?shaded)))
  (flip (unsubstantial ?shaded) @nothing {?subject ?shaded ?target}))

; (excuse-lies ?thing ?before) - the acts @self could say explain away a link to ?thing, a thing of
; his, each ended before ?before: the acts excuse-links names. From an innocent man the same line is the
; truth.
(define-func excuse-lies (?thing ?before)
  (bind (thing-kind ?thing) ?kind)
  (bind [] ?excuses)
  (for-each-row excuse-links /(act ?act)
    (bind (concat ?excuses ?act) ?excuses))
  ?excuses)
