; ----------------------------------------------------------------------------
; speech.mc - what follows from a line being said, and what a listener does with one he hears.
;
; No act-belief is made here. {@self SAY <msg> <audience>} is minted by the action
; pipeline when a SAY proposal wins selection and externalized to the abs mind at
; promotion; SAY.mc's (xaction ?xsay) hands line-said that ABS twin when the line has been said
; to its end.
;
; A DIRECTED say stamps the addressee in the act's aux (the per-listener "told"
; dedup); a BROADCAST leaves it absent. Which voice it is said in is (voice-sound ..)
; (funcs/talk.mc), the voice the line rides, which the say driver measures by too.
; ----------------------------------------------------------------------------


; ----------------------------------------------------------------------------
; adopt-heard-msg - the LISTENER half of a speech act, as content.
;
; line-said above has a line reach its hearers; this decides what a listener
; DOES with one he heard, and holds two pieces of world knowledge: that a
; QUESTION carries no assertable facts, and that a heard fact is
; SOURCED from the utterance that carried it rather than from one's own eyes.
;
; The engine calls it once per (utterance, listener), with the listener as @self, and passes
; ?SAY, this listener's own {<speaker> SAY <msg> <audience>} record: its target is the heard
; message (his own mental copy), its subject the speaker (@i) and its auxiliary the audience
; (@you), each as he holds them; @nothing for a broadcast.
; What stays in C++ is the boundary, not the policy: the dead-listener skip and
; the mind-space guard are crash-prevention invariants about the abs/mental
; seam, and the run-profile notes are instrumentation. The adopted beliefs come
; back so the engine can count them for the dropped-utterance detector; @nothing
; says the line carries no fact by design - a question, an "I don't know", a
; formulaic with nothing in it to adopt - and is never counted as dropped.
; ----------------------------------------------------------------------------

(define-func absorb-heard-fact (?fact ?SAY)
  (cond
    (case (is-belief ?fact)
      ; HOW this mind came to know it: the utterance, not its own eyes.
      ; Interrogation and the re-tell cascade both read that link.
      (add-source ?fact ?SAY)
      (set-heard ?fact ?SAY)
      (if (claim-known-false ?fact)
          (then (hold-false ?fact))
          (else (wonder-when ?fact))))
    ; A told act of his own is no belief of his (a mind knows what it did): only what its speaker
    ; claims, weighed against his memory whenever it is asked of (contradicting, funcs/lies.mc).
    (case (is-content-relation ?fact)
      (set-heard ?fact ?SAY))))

; (wonder-when ?fact) - the fact ?fact @self took in over an OPEN interval - its start unknown, its end an
; instant: told with no time, so before the line (Marcus 2026-12-03) - leaves him wondering when it was:
; the episode with an @unknown start, as a when-question asks it. His own curiosity asks it
; (want-to-know-driver); the line never waits on it. Not when he already holds when it began.
(define-func wonder-when (?fact)
  (bind (as-content-relation ?fact) ?episode)
  (bind (end-time ?fact) ?end)
  (if (and (says-so ?fact) (unknown (start-time ?fact)) (not (unknown ?end)) (neq ?end @ongoing)
           (not (found-when ?episode)) (not (wondered-when ?episode)))
      (then (begin-belief {@self wonder ?episode}))))

; (found-when ?episode) - @self holds when the episode ?episode, a content relation, began: a belief of it, its
; start known.
(define-func found-when (?episode)
  (bind (episode-held ?episode) ?held)
  (and (is-belief ?held) (not (unknown (start-time ?held)))))

; (episode-held ?episode) - the belief @self holds of the episode the content relation ?episode says - its
; subject, label and target, at any time - the first whose start he holds, else any; @nothing for none.
(define-func episode-held (?episode)
  (bind ?episode.label ?label)
  (bind @nothing ?held)
  (for-each ?belief (every <ever-held ?episode.subject ?label ?episode.target>:@o)
    (if (unsubstantial ?held) (then (bind ?belief ?held)))
    (if (not (unknown (start-time ?belief))) (then (bind ?belief ?held) (break))))
  ?held)

; (wondered-when ?episode) - @self wonders when the episode ?episode, a content relation, was.
(define-func wondered-when (?episode)
  (bind @false ?wondered)
  (for-each ?wonder (every {@self wonder ?})
    (bind ?wonder.target ?asked)
    (if (and (is-content-relation ?asked) (eq ?asked.label ?episode.label) (unknown (start-time ?asked))
             (same-thing ?asked.subject ?episode.subject) (same-thing ?asked.target ?episode.target))
        (then (bind @true ?wondered) (break))))
  ?wondered)

; (same-thing ?one ?other) - ?one and ?other, each a thing or a kind, are the same one.
(define-func same-thing (?one ?other)
  (or (and (is-object ?one) (is-object ?other) (eq ?one ?other))
      (and (is-kind ?one) (is-kind ?other) (eq ?one ?other))))

; (hold-false ?fact) - @self holds the claim ?fact told him false: its denial, which stands in its place
; (the claim that he was not somewhere, denied, says he was).
(define-func hold-false (?fact)
  (bind ?fact.subject ?subject)
  (bind ?fact.label ?label)
  (bind ?fact.target ?target)
  (bind ?fact.auxiliary ?auxiliary)
  (bind (place-of ?fact) ?place)
  (bind (start-time ?fact) ?start)
  (bind (end-time ?fact) ?end)
  (if (says-so ?fact)
      (then (begin-belief {?subject ?label ?target ?auxiliary /not /(at ?place) /(i ?start ?end)}))
      (else (begin-belief {?subject ?label ?target ?auxiliary /(at ?place) /(i ?start ?end)}))))

; (claim-known-false ?fact) - ?fact, told @self of himself, is one his own memory says is false
; (contradicted): "Pirouet saw you throw it in the sea" when he hid it under the gorse. He holds it as
; false; what the speaker believes is the who-knows entry set-heard wrote, and it ties nothing (Merlin
; docs/plans/deception_plan.md, step 7, RULED 7.5 (b)). An act of his own is his memory's alone to say: a
; told act is not a claim of this kind. A claim of no time ("you were on the cove path") is false when he
; was never there.
(define-func claim-known-false (?fact)
  (and (eq ?fact.subject @self) (not (is-act ?fact)) (contradicted ?fact @nothing)))

; (adopt-authority-introduction ?msg ?speaker ?SAY) - the hearer takes ?speaker to hold a job of
; the kind he introduced himself by: the job he already knows him to hold of that kind, else a
; new one.
(define-func adopt-authority-introduction (?msg ?speaker ?SAY)
  (bind (nth k-formulaic-office-field ?msg) ?kind)
  (absorb-heard-fact (begin-belief {?speaker job (o ?kind {?speaker job @o})}) ?SAY))

; (asked-content-relation ?msg) - the fact the line ?msg answers for @self: what the question of his own that it
; replies to asks (its reply-to rider, replied-to), left open (as-content-relation); a question that asks no content relation -
; which man one is, who he is - answers the man it asks after. @nothing when the line replies to no
; question of @self's: an answer he overhears to another man's question names that man's line, not his.
(define-func asked-content-relation (?msg)
  (bind @nothing ?answered)
  (bind (replied-to ?msg) ?replied)
  (if (and (is-belief ?replied) (eq ?replied.subject @self) (matches ?replied.target (qs ?..)))
      (then
        (bind (nth k-msg-first-content-field ?replied.target) ?question)
        (bind (as-content-relation ?question) ?answered)
        (if (not (is-content-relation ?answered))
            (then (bind (asked-in ?question) ?answered)))))
  ?answered)

; (adopt-not-knowing ?speaker ?SAY) - ?speaker answered "I don't know" (?SAY) to a question @self
; inquired of him: the hearer takes him not to know what it asked - of which man one is, anything of
; him but his name.
(define-func adopt-not-knowing (?speaker ?SAY)
  (bind (asked-content-relation ?SAY.target) ?asked)
  (cond (case (is-content-relation ?asked) (set-knows /not ?speaker (as-content-relation ?asked) ?SAY))
        (case (is-object ?asked) (set-knows /not ?speaker {?asked !name ?} ?SAY))))

; (adopt-withholding ?speaker ?SAY) - ?speaker refused or rebuffed (?SAY) a question @self inquired of
; him: the hearer takes him to withhold what it asked from @self.
(define-func adopt-withholding (?speaker ?SAY)
  (bind (asked-content-relation ?SAY.target) ?asked)
  (if (is-content-relation ?asked)
      (then (absorb-heard-fact (begin-belief {?speaker withhold ?asked @self}) ?SAY))))

; (identity-asked ?speaker ?msg) - the man @self asked ?speaker which one he is, or the rest of whose
; name he asked, when his msg ?msg replies to that question (its reply-to rider) and answers it bare;
; @nothing otherwise - a reply in whole facts says whom each is about.
(define-func identity-asked (?speaker ?msg)
  (bind @nothing ?asked)
  (if (and (matches ?msg (msg ?..)) (is-belief (replied-to ?msg)) (not (whole-facts ?msg)))
      (then (bind (whom-asked (asked-content-relation ?msg)) ?asked)))
  ?asked)

; (whole-facts ?msg) - the line ?msg says whole facts, a content relation or a list of them, not a bare value.
(define-func whole-facts (?msg)
  (bind (head (msg-sentences ?msg)) ?said)
  (or (is-content-relation ?said) (is-list ?said)))

; The engine's hear hook: what the line says is adopted (adopt-heard-content); a line said to him or
; his talk tells him whether its speaker is busy (note-busy); a line said to @self, or to a talk he is in
; (a goodbye), gets what he makes of it on its record (note-reply-state, funcs/talk.mc). The talk a hail of him is made in he holds as
; started within an activity once he takes it up (tasks/take-up-task.mc). A line that waits on what its
; speaker meant carries no fact yet by design: @nothing.
(define-func /hear adopt-heard-msg (?SAY)
  (bind (tolerate (adopt-heard-content ?SAY)) ?adopted)
  (note-busy ?SAY)
  (bind @false ?waits)
  (bind ?SAY.auxiliary ?audience)
  (if (or (eq ?audience @self) (and (is-object ?audience) (is-a ?audience talk) (in-talk @self ?audience)))
      (then (bind (tolerate (note-reply-state ?SAY)) ?waits)))
  (if ?waits
      (then @nothing)
      (else ?adopted)))

; (note-busy ?SAY) - the line ?SAY, said to @self or to a talk he is in, leaves him holding its speaker
; busy when it is a busy line (busy-reason, funcs/talk.mc), and frees him of it when it is any other.
(define-func note-busy (?SAY)
  (bind ?SAY.subject ?speaker)
  (bind ?SAY.auxiliary ?audience)
  (if (and (is-object ?speaker)
           (or (eq ?audience @self) (and (is-object ?audience) (is-a ?audience talk) (in-talk @self ?audience))))
      (then
        (end-belief {?speaker busy ?})
        (if (substantial (busy-reason ?SAY.target))
            (then (begin-belief {?speaker busy ?SAY}))))))

(define-func adopt-heard-content (?SAY)
  (bind ?SAY.target ?msg)
  (bind ?SAY.subject ?speaker)
  (if (matches ?msg (formulaic authority-opening ?..))
      (then (adopt-authority-introduction ?msg ?speaker ?SAY)))
  (if (matches ?msg (msg @unknown))
      (then (adopt-not-knowing ?speaker ?SAY)))
  (if (or (matches ?msg (formulaic question-refusal ?..)) (matches ?msg (formulaic answer-rebuff)))
      (then (adopt-withholding ?speaker ?SAY)))
  ; A QUESTION is not a claim. The heard {asker SAY (qs ..)} record IS the
  ; deliverable - respond answers it straight off that record - and adopting the
  ; asked pattern would turn a man's question into this listener's belief.
  (if (or (matches ?msg (qs ?..)) (matches ?msg (msg @unknown)))
    (then
      ; A question names whom it asks about: the talk notes those @self holds, so a pronoun after
      ; it can mean them.
      (if (matches ?msg (qs ?..))
          (then (record-heard ?SAY (shared-talk ?speaker))))
      @nothing)
    (else
      ; The answer to "which one?" or "Tom who?" tells the man asked about apart - it is read as
      ; facts about him, never as a claim of its own: a name answered lands on him, not on whoever
      ; else holds it. @fail binds through: an undecodable message is no facts,
      ; not an abort.
      (bind (identity-asked ?speaker ?msg) ?asked)
      (if (is-object ?asked)
          (then (tolerate (answer-identity ?SAY ?asked (shared-talk ?speaker))): ?out)
          (else (tolerate (adopt-msg /described ?SAY (shared-talk ?speaker))): ?out))
      (if (is-list ?out)
        (then (for-each ?fact ?out (absorb-heard-fact ?fact ?SAY)))
        (else (absorb-heard-fact ?out ?SAY)))
      (flip (and (matches ?msg (formulaic ?..)) (not (is-list ?out)) (not (is-belief ?out))) @nothing ?out))))

; (set-heard ?fact ?SAY) - the fact ?fact @self took from the line ?SAY he heard: its speaker knows
; it, and so does everyone else the line was said to.
(define-func set-heard (?fact ?SAY)
  (bind (as-content-relation ?fact) ?content-relation)
  (set-fact-told ?content-relation ?SAY.subject ?SAY)
  (if (substantial ?SAY.auxiliary)
      (then (set-fact-heard-by ?content-relation ?SAY.auxiliary ?SAY))))

; (owed-reply ?line) - the line ?line, heard now, is owed a reply by @self: its kind is owed wherever
; it is said (a question, a flirt), or, presented, owed from a participant of the talk he is in - but not a
; statement that answers what he asked (answers-asked), unless it presses him on a crime of his (pressing-statement,
; funcs/talk.mc) or tells of him what his memory holds false (told-false-of-me), which he answers whatever he
; was waiting on, nor a goodbye once he has said his own.
(define-func owed-reply (?line)
  (bind ?line.subject ?speaker)
  (bind (line-kind ?line) ?kind)
  (bind (said-in ?line) ?talk)
  (and (neq ?speaker @self)
       (not (and (eq ?kind statement) (substantial (asked-content-relation ?line.target)) (answers-asked ?line)
                 (not (pressing-statement ?line)) (not (told-false-of-me ?line))))
       (not (and (eq ?kind farewell) (took-leave ?talk (any /most-substantial {?talk participant @self}))))
       (or (has-flag ?kind answer-owed)
           (and (has-flag ?kind answer-owed-in-talk) (presented-lod) (in-same-talk @self ?speaker)))))

; (answers-asked ?line) - the statement ?line answers the question of @self's it replies to: a bare
; answer ("My brother."), or facts of the man or the content relation it asked after - any statement, of a question
; that asks no man or content relation ("What's new?"). Told something else - "Walter is alive" after "Who's this
; Thomas Baker?" - it is a line of its own, owed its own reply.
(define-func answers-asked (?line)
  (bind (asked-content-relation ?line.target) ?asked)
  (bind @false ?answers)
  (cond (case (unsubstantial ?asked) (bind @true ?answers))
        (case (not (whole-facts ?line.target)) (bind @true ?answers))
        (else
          (for-each ?told (told-claims ?line)
            (bind (cond (case (is-object ?asked)
                          (or (and (is-object ?told.subject) (eq ?told.subject ?asked))
                              (and (is-object ?told.target) (eq ?told.target ?asked))))
                        (case (is-content-relation ?asked) (eq ?told.label ?asked.label))
                        (else @false))
                  ?answers)
            (if ?answers (then (break))))))
  ?answers)

; (note-reply-state ?SAY) - the line ?SAY just said to @self gets, on its record in the talk it was
; said in, what he makes of it: a reply owed, when he holds his part in that talk - a line said to
; a man still only hailed is answered by his taking the hail up or turning it down - and what it
; waits on. @true when it waits on what its speaker meant, so nothing it says is taken in yet.
(define-func note-reply-state (?SAY)
  (bind (said-in ?SAY) ?talk)
  (bind @false ?waits)
  (if (substantial ?talk)
      (then
        (bind (and (in-talk @self ?talk) (eq (tolerate (owed-reply ?SAY)) @true)) ?owed)
        (wonder-told-identities ?SAY)
        (bind (line-wait ?SAY ?owed) ?wait)
        (if ?owed
            (then (bb-public-write-rec ?talk bbk-line ?SAY /(reply owed))))
        (if (substantial ?wait)
            (then (bb-public-write-rec ?talk bbk-line ?SAY /(waits-on ?wait))))
        (note-awaited ?SAY ?wait)
        (bind (and (substantial ?wait) (not (waits-on-identity ?wait))) ?waits)))
  ?waits)

; (wonder-told-identities ?line) - the men the statement ?line said to @self tells him of, known only
; from lines, wonder him who they are as he hears it, so the line can wait on his asking.
(define-func wonder-told-identities (?line)
  (bind (told-fact ?line) ?fact)
  (if (is-belief ?fact)
      (then
        (wonder-identity ?fact.subject)
        (wonder-identity ?fact.target))))
