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

(include "../macros/formulaic-macros.mc")

; (line-said ?xsay ?SAY ?audience) - @self has said the line ?SAY to ?audience to its end, ?xsay its
; world record. Whoever it is for hears it (deliver-line): the people on the board of the talk it is
; said in (line-hearers, funcs/talk.mc) who are within its earshot - the rest of the room is not
; listening - or, said in no talk or to nobody, everyone within its earshot. It is logged in the talk
; it went into (log-said), which writes the hail record when it is an opening. And a man with a
; mind notes the line in his own record of that talk (record-said) and whom it has told what
; (set-told).
(define-func line-said (?xsay ?SAY ?audience)
  (deliver-line ?xsay (voice-sound ?SAY.target) (line-hearers ?audience))
  (bind (log-said ?SAY ?audience) ?talk)
  (if (is-npc)
      (then
        (record-said ?SAY.target ?talk)
        (set-told ?SAY ?audience))))

; ----------------------------------------------------------------------------
; adopt-heard-msg - the LISTENER half of a speech act, as content.
;
; line-said above has a line reach its hearers; this decides what a listener
; DOES with one he heard, and holds three pieces of world knowledge: that a
; QUESTION carries no assertable facts, that a heard fact is
; SOURCED from the utterance that carried it rather than from one's own eyes,
; and that hearing about someone makes them an acquaintance.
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
  (if (is-belief ?fact)
    (then
      ; HOW this mind came to know it: the utterance, not its own eyes.
      ; Interrogation and the re-tell cascade both read that link.
      (add-source ?fact ?SAY)
      (set-heard ?fact ?SAY)
      (bind ?fact.subject ?subj)
      ; PEOPLE only. A heard fact can subject a BUILDING - the enclosure deixis
      ; carries household facts about the home - and an acquaintance tie to a
      ; building would put it in a social circle, where death-propagation would
      ; try to enter its mind.
      (if (and (is-a ?subj [k human])
               (neq ?subj @self))
        (then (begin-belief {@self acquaintance ?subj}))))))

; (adopt-authority-introduction ?msg ?speaker ?SAY) - the hearer takes ?speaker to hold a job of
; the kind he introduced himself by: the job he already knows him to hold of that kind, else a
; new one.
(define-func adopt-authority-introduction (?msg ?speaker ?SAY)
  (bind (nth (k-formulaic-office-field) ?msg) ?kind)
  (absorb-heard-fact (begin-belief {?speaker job (o ?kind {?speaker job @o})}) ?SAY))

; (asked-clause ?speaker) - the fact a line ?speaker says to @self now answers: the clause the question
; of the inquire @self has made of him and still waits on (awaited-inquire, funcs/talk.mc) asks, what it
; asks left open (clausify); a question that asks no clause - which man one is, who he is - answers what
; @self wondered about when that caused the asking, else the man it asks after. @nothing when @self waits
; on no answer of his.
(define-func asked-clause (?speaker)
  (bind @nothing ?answered)
  (bind (awaited-inquire ?speaker) ?inquire)
  (if (is-belief ?inquire)
      (then
        (bind (nth (k-msg-first-content-field) ?inquire.auxiliary) ?question)
        (bind (clausify ?question) ?answered)
        (if (not (is-clause ?answered))
            (then
              (bind (nth 1 ?question) ?answered)
              (bind (caused-by ?inquire {@self wonder ?}) ?wonder)
              (if (is-belief ?wonder)
                  (then (bind ?wonder.target ?answered)))))))
  ?answered)

; (adopt-not-knowing ?speaker ?SAY) - ?speaker answered "I don't know" (?SAY) to a question @self
; inquired of him: the hearer takes him not to know what it asked - of which man one is, anything of
; him but his name.
(define-func adopt-not-knowing (?speaker ?SAY)
  (bind (asked-clause ?speaker) ?asked)
  (cond (case (is-clause ?asked) (set-knows /not ?speaker (clausify ?asked /strip-interval) ?SAY))
        (case (is-object ?asked) (set-knows /not ?speaker {?asked !name ?} ?SAY))))

; (adopt-withholding ?speaker ?SAY) - ?speaker answered "none of your business" (?SAY) to a
; question @self inquired of him: the hearer takes him to withhold what it asked from @self.
(define-func adopt-withholding (?speaker ?SAY)
  (bind (asked-clause ?speaker) ?asked)
  (if (is-clause ?asked)
      (then (absorb-heard-fact (begin-belief {?speaker withhold ?asked @self}) ?SAY))))

; (identity-asked ?speaker ?msg) - the man @self asked ?speaker which one he is, or the rest of whose
; name he asked, when his reply ?msg answers that question; @nothing otherwise.
(define-func identity-asked (?speaker ?msg)
  (bind @nothing ?asked)
  (if (matches ?msg (msg /reply ?..))
      (then (bind (whom-asked (asked-clause ?speaker)) ?asked)))
  ?asked)

; The engine's hear hook: what the line says is adopted (adopt-heard-content), and a line said to
; @self gets what he makes of it on its record (note-reply-state, funcs/talk.mc). A line that waits on what its
; speaker meant carries no fact yet by design: @nothing.
(define-func /hear adopt-heard-msg (?SAY)
  (bind (tolerate (adopt-heard-content ?SAY)) ?adopted)
  (bind @false ?waits)
  (if (eq ?SAY.auxiliary @self)
      (then (bind (tolerate (note-reply-state ?SAY)) ?waits)))
  (if ?waits
      (then @nothing)
      (else ?adopted)))

(define-func adopt-heard-content (?SAY)
  (bind ?SAY.target ?msg)
  (bind ?SAY.subject ?speaker)
  (if (matches ?msg (formulaic ? opening-phrase authority ?..))
      (then (adopt-authority-introduction ?msg ?speaker ?SAY)))
  (if (matches ?msg (msg ? @unknown))
      (then (adopt-not-knowing ?speaker ?SAY)))
  (if (matches ?msg (formulaic ? refusal answer))
      (then (adopt-withholding ?speaker ?SAY)))
  ; A QUESTION is not a claim. The heard {asker SAY (qs ..)} record IS the
  ; deliverable - respond answers it straight off that record - and adopting the
  ; asked pattern would turn a man's question into this listener's belief.
  (if (or (matches ?msg (qs ?..)) (matches ?msg (msg ? @unknown)))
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
          (else (tolerate (adopt-msg ?SAY (shared-talk ?speaker))): ?out))
      (if (is-list ?out)
        (then (for-each ?fact ?out (absorb-heard-fact ?fact ?SAY)))
        (else (absorb-heard-fact ?out ?SAY)))
      (flip (and (matches ?msg (formulaic ?..)) (not (is-list ?out)) (not (is-belief ?out))) @nothing ?out))))
