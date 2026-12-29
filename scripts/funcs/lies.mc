; ----------------------------------------------------------------------------
; lies.mc - what a line says that a man believes, what it costs him to say, whether a listener could
; contradict it, and the rewordings a lie is made of (Merlin docs/social/deception.md). The vet (formulate-utterance,
; funcs/utterance.mc) weighs them; nothing here chooses.
; ----------------------------------------------------------------------------

; ---------------------------------------------------------------- what a line says, believed

; (beliefs-saying ?content-relation) - every belief of @self's that says ?content-relation, a thing said - itself when it is a
; belief, else what a search of it finds (as-search: a field it holds @unknown any value) - at any
; probability of its sign.
(define-func beliefs-saying (?content-relation)
  (cond (case (is-belief ?content-relation) [?content-relation])
        (else
          (bind ?so (says-so ?content-relation))
          (bind ?saying [])
          (for-each ?belief (every (as-search ?content-relation))
            (if (eq (says-so ?belief) ?so) (then (bind ?saying (concat ?saying ?belief)))))
          ?saying)))

; (said-beliefs ?line) - the beliefs of @self's the line ?line says: for each content relation it says, every belief
; of his saying it (beliefs-saying); a bare value is read against the question its /reply-to names.
(define-func said-beliefs (?line)
  (bind ?said [])
  (for-each ?content-relation (said-content-relations ?line)
    (bind ?said (concat ?said (beliefs-saying ?content-relation))))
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
  (bind ?certainty @true)
  (for-each ?content-relation (said-content-relations ?line ?qs ?asker)
    (bind ?surest @nothing)
    (for-each ?belief (beliefs-saying ?content-relation)
      (bind ?sure (belief-certainty ?belief))
      (if (or (unsubstantial ?surest) (> (certainty-rank ?sure) (certainty-rank ?surest))) (then (bind ?surest ?sure))))
    (if (and (substantial ?surest) (< (certainty-rank ?surest) (certainty-rank ?certainty))) (then (bind ?certainty ?surest))))
  ?certainty)

; (holds-item ?list ?item) - ?item is an item of the list ?list.
(define-func holds-item (?list ?item)
  (bind ?held @false)
  (for-each ?each ?list
    (if (eq ?each ?item) (then (bind ?held @true) (break))))
  ?held)

; ---------------------------------------------------------------- what saying it costs

; (hearers-of ?audience) - the men a line @self says to ?audience - a man, a talk, or nobody in
; particular - reaches, himself left out.
(define-func hearers-of (?audience)
  (bind ?hearers [])
  (for-each ?person (reached-by ?audience)
    (if (and (is-object ?person) (neq ?person @self)) (then (bind ?hearers (concat ?hearers ?person)))))
  ?hearers)

; (told-already ?belief ?listener) - @self takes ?listener to know ?belief already: telling him it again
; brings nothing new on him.
(define-func told-already (?belief ?listener)
  (bind ?known (knows ?listener (as-content-relation ?belief)))
  (and (neq ?known @unknown) (neq ?known @false)))

; (disclosure-cost ?belief ?audience) - what it costs @self that those ?audience reaches believe
; ?belief, the costliest of them: its secret's cost (secret-cost) and the norms telling it breaks
; (norm-cost), nothing toward a man who knows it already; and, said even to a man who claims it, the
; link to a crime of his it bears out (link-share, funcs/links.mc): a claim conceded is a link
; established.
(define-func disclosure-cost (?belief ?audience)
  (bind ?cost 0.0)
  (for-each ?listener (hearers-of ?audience)
    (bind ?told (flip (told-already ?belief ?listener) 0.0 (+ (secret-cost ?belief ?listener) (norm-cost ?belief ?listener ?audience))))
    (bind ?cost (max ?cost (+ ?told (link-share ?belief ?listener)))))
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
  (bind ?costly [])
  (for-each ?belief (said-beliefs ?draft)
    (if (or (crime-kept ?belief) (> (disclosure-cost ?belief ?listener) 0.0))
        (then (bind ?costly (concat ?costly ?belief)))))
  ?costly)

; ---------------------------------------------------------------- whether it would be caught

; (apart-places ?here ?there) - ?here and ?there are two places no one is at at once: neither is the
; other, nor in the same building.
(define-func apart-places (?here ?there)
  (bind ?building (spatial ?here building))
  (and (is-object ?here) (is-object ?there) (neq ?here ?there)
       (or (unsubstantial ?building) (neq ?building (spatial ?there building)))))

; (placed-at ?held ?place) - the beliefs or content relations of ?held placed at ?place; all of them when ?place
; is no place.
(define-func placed-at (?held ?place)
  (bind ?at [])
  (for-each ?each ?held
    (if (or (not (is-object ?place)) (same-place (place-of ?each) ?place)) (then (bind ?at (concat ?at ?each)))))
  ?at)

; (placed-apart ?held ?place) - the beliefs or content relations of ?held that, saying they are so, are placed
; apart from ?place (apart-places).
(define-func placed-apart (?held ?place)
  (bind ?apart [])
  (for-each ?each ?held
    (if (and (says-so ?each) (apart-places ?place (place-of ?each))) (then (bind ?apart (concat ?apart ?each)))))
  ?apart)

; (held-only-as ?claim ?held) - nothing of ?held but ?claim itself: the claim, adopted as he heard it,
; is no memory of his that bears it out. A claim he did not adopt (a told act of his own) is none of ?held.
(define-func held-only-as (?claim ?held)
  (bind ?adopted (is-belief ?claim))
  (bind ?only @true)
  (for-each ?each ?held
    (if (or (not ?adopted) (neq ?each ?claim)) (then (bind ?only @false) (break))))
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
  (bind ?subject ?claim.subject)
  (bind ?whereabouts (eq ?claim.label be))
  (bind ?label (flip ?whereabouts ? ?claim.label))
  (bind ?target (flip (or ?whereabouts (unknown ?claim.target)) ? ?claim.target))
  (bind ?auxiliary (flip (or ?whereabouts (unknown ?claim.auxiliary)) ? ?claim.auxiliary))
  (bind ?place (flip (is-object (place-of ?claim)) (place-of ?claim) @nothing))
  (bind ?when (what-interval ?claim))
  (bind ?so (says-so ?claim))
  (bind ?told (is-object ?who))
  (bind ?denied (cond (case (and ?told ?so) (knows-every ?who {?subject ?label ?target ?auxiliary /not /(during ?when)}))
                      (case ?told (knows-every ?who {?subject ?label ?target ?auxiliary /(during ?when)}))
                      (case ?so (every {?subject ?label ?target ?auxiliary /not /(during ?when)} /(limit k-memories-weighed)))
                      (else (every {?subject ?label ?target ?auxiliary /(during ?when)} /(limit k-memories-weighed)))))
  (bind ?placed (and ?so (is-object ?place) (is-object ?subject)))
  (bind ?seeable (and ?placed (not (unknown (start-time ?claim)))))
  (bind ?seen (flip (and ?placed ?told) (seen-by ?who ?subject ?when) []))
  (bind ?absent (cond (case (not ?placed) @false)
                      (case ?told (and (empty (knows-every ?who {?subject ? ? ? /(at ?place) /(during ?when)}))
                                       (empty (placed-at ?seen ?place))))
                      (else (held-only-as ?claim (every <at ?subject ?place ?when /(limit 2)>:@o)))))
  (bind ?then (cond (case (not ?absent) @false)
                    (case ?told (concat (knows-every ?who {?subject ? ? ? /(during ?when)}) ?seen))
                    (else (every <doing ?subject ?when /(limit k-memories-weighed)>))))
  (bind ?seer (cond (case (not ?seeable) @nothing)
                    (case (or (eq ?who ?subject) (not ?told)) @nothing)
                    (else (any /most-substantial <at ?who ?place ?when>:@o))))
  (if (and ?seeable (not ?told) (neq ?subject @self) (unsubstantial (any <at ?subject ?place ?when>)))
      (then (bind ?seer (any /most-substantial <at @self ?place ?when>:@o))))
  (bind ?against (placed-at ?denied ?place))
  (if (and (empty ?against) ?so (not ?told) (eq ?subject @self) (is-act ?claim))
      (then (bind ?against (own-acts-against ?label ?target ?auxiliary ?when))))
  (if (and (empty ?against) ?absent) (then (bind ?against (placed-apart ?then ?place))))
  (if (and (empty ?against) (substantial ?seer)) (then (bind ?against [?seer])))
  ?against)

; (own-acts-against ?label ?target ?auxiliary ?when) - the acts @self lived through during ?when, the
; first he did to ?target first ("No, I found him"), when he lived through none of ?label on ?target then;
; empty when he did it, or lived through nothing then.
(define-func own-acts-against (?label ?target ?auxiliary ?when)
  (bind ?lived [])
  (bind ?first @nothing)
  (if (unsubstantial (any {@self ?label ?target ?auxiliary /(during ?when)} (where (saw-it @o))))
      (then (bind ?acts (every <doing @self ?when (where (and (is-act @o) (saw-it @o))) /(limit k-memories-weighed)>))
            (for-each ?act ?acts
              (if (and (is-object ?target) (is-object ?act.target) (eq ?act.target ?target)
                       (or (unsubstantial ?first) (began-before ?act ?first)))
                  (then (bind ?first ?act))))
            (for-each ?act ?acts
              (if (or (unsubstantial ?first) (neq ?act ?first)) (then (bind ?lived (concat ?lived ?act)))))))
  (flip (substantial ?first) (concat [?first] ?lived) ?lived))

(define-func contradicted (?claim ?who)
  (not (empty (contradicting ?claim ?who))))

; (seen-by ?who ?subject ?when) - what @self holds of ?subject during ?when that ?who saw: each of it at
; a place @self holds ?who at then (COPRESENCE, Marcus 2026-12-01).
(define-func seen-by (?who ?subject ?when)
  (bind ?seen [])
  (if (and (is-object ?who) (is-object ?subject) (neq ?who ?subject))
      (then (for-each ?there (every <doing ?subject ?when /(limit k-memories-weighed)>)
              (bind ?place (place-of ?there))
              (if (and (is-object ?place) (substantial (any <at ?who ?place (what-interval ?there)>)))
                  (then (bind ?seen (concat ?seen ?there)))))))
  ?seen)

; ---------------------------------------------------------------- the rewordings

; (omit-lie ?line ?costly) - ?line with every item that says a belief of ?costly left out, a beat of a
; telling whole; @nothing said when nothing is left. Leaving a thing out asserts nothing false.
(define-func omit-lie (?line ?costly)
  (bind ?kept [])
  (for-each ?item (msg-sentences /whole ?line)
    (bind ?costs @false)
    (for-each ?belief (said-beliefs (msg-keeping ?line [?item]))
      (if (holds-item ?costly ?belief) (then (bind ?costs @true) (break))))
    (if (not ?costs) (then (bind ?kept (concat ?kept ?item)))))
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
  (bind ?places [])
  (for-each ?habit (every <frequents ?subject ? ? (where (part-during @o.auxiliary ?when))>:@o)
    (bind ?places (concat ?places ?habit.target)))
  (any /most-substantial {?subject /pres home ?home})
  (if (substantial ?home) (then (bind ?places (concat ?places ?home))))
  ?places)

; (activity-lies ?where) - the acts @self could say the subject of ?where, a content relation that puts him
; somewhere, was doing in its time instead: each activity alibi-activities names, at each place of its
; kind @self knows of, or at none. An act he never did, as caught-chance weighs it, invites the question.
(define-func activity-lies (?where)
  (bind ?subject ?where.subject)
  (bind ?when (what-interval ?where))
  (bind ?place @nothing)
  (bind ?claims [])
  (bind ?venues [])
  (for-each-row alibi-activities /(act ?act) /(venue ?venue)
    (cond (case (is-kind ?venue)
                (for-each ?known (every {? address ?} (where (is-a @o.subject ?venue)) /(limit k-memories-weighed))
                  (bind ?venues (concat ?venues ?known.subject))))
          (else (bind ?claims (concat ?claims ?act)))))
  (for-each ?place ?venues
    (for-each-row alibi-activities /(act ?act) /(venue ?venue)
      (if (and (is-kind ?venue) (is-a ?place ?venue)) (then (bind ?claims (concat ?claims ?act))))))
  ?claims)

; (shade-stance ?belief ?reversed) - the stance or bond ?belief holds, shaded: a stance band to the same
; level of the opposite sign when ?reversed (wish-ill - "Liked him well enough"), else stepped toward
; nothing ("We had our differences"); a bond to the weakest one, an acquaintance ("To nod to"). A content relation
; of the same subject and target, @nothing when the shading says nothing.
(define-func shade-stance (?belief ?reversed)
  (bind ?label ?belief.label)
  (bind ?subject ?belief.subject)
  (bind ?target ?belief.target)
  (bind ?shaded @nothing)
  (for-each-row signal-verbs /(dim ?dim) /(neg0 ?neg0) /(neg1 ?neg1) /(pos0 ?pos0) /(pos1 ?pos1) /(pos2 ?pos2)
    (cond (case (eq ?label ?neg0) (bind ?shaded (flip ?reversed ?pos0 @nothing)) (break))
          (case (eq ?label ?neg1) (bind ?shaded (flip ?reversed ?pos1 ?neg0)) (break))
          (case (eq ?label ?pos0) (bind ?shaded (flip ?reversed ?neg0 @nothing)) (break))
          (case (eq ?label ?pos1) (bind ?shaded (flip ?reversed ?neg1 ?pos0)) (break))
          (case (eq ?label ?pos2) (bind ?shaded (flip ?reversed ?neg1 ?pos1)) (break))))
  (if (and (unsubstantial ?shaded) (neq ?label acquaintance)
           (matches ?belief {? relationship ?}))
      (then (bind ?shaded acquaintance)))
  (flip (unsubstantial ?shaded) @nothing {?subject ?shaded ?target}))

; (excuse-lies ?thing ?before) - the acts @self could say explain away a link to ?thing, a thing of
; his, each ended before ?before: the acts excuse-links names. From an innocent man the same line is the
; truth.
(define-func excuse-lies (?thing ?before)
  (bind ?kind (thing-kind ?thing))
  (bind ?excuses [])
  (for-each-row excuse-links /(act ?act)
    (bind ?excuses (concat ?excuses ?act)))
  ?excuses)
