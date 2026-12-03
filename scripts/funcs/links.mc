; ----------------------------------------------------------------------------
; links.mc - HOW CORNERED HE IS (Merlin docs/plans/deception_plan.md, "What makes knowledge
; incriminating", "Step 7, drafted"): what @self takes a man to know that, taken together, ties him or a
; thing of his to a crime of his - the four links the detective works by. Nothing is stored: each link is
; read off the who-knows table and the lies he told that man when it is asked.
;   MOTIVE      - a state of his toward the victim (the debt, the bond): "you owed Kerrigan eleven pounds".
;   MEANS       - a thing he owns placed at the crime's spot in its hour.
;   OPPORTUNITY - he himself at the crime's spot in its hour; weak, and no link, where his ordinary life
;                 takes him there then (his habit at the spot, Marcus 2026-12-01).
;   A BROKEN STORY - a lie he told that man that the man can contradict (contradicted, funcs/lies.mc); a
;                 lie caught once stays a link to that man after (the LIED-TO entry stands).
; A claim his own memory says is false ties nothing: its entry matches none of his own beliefs.
; ----------------------------------------------------------------------------

; (crime-span ?crime) - the hour around the crime ?crime the links read: its interval widened by the
; margin his whereabouts are kept secret for (k-exposes-whereabouts-hours, classify-secret-crime.mc).
(define-func crime-span (?crime)
  (bind (seconds k-exposes-whereabouts-hours h) ?margin)
  (interval (- (start-time ?crime) ?margin) (+ (end-time ?crime) ?margin)))

; (link-opportunity ?who ?crime) - ?who holds @self at the crime ?crime's spot in its hour, and no habit
; of his takes him there then.
(define-func link-opportunity (?who ?crime)
  (bind (place-of ?crime) ?place)
  (bind (crime-span ?crime) ?span)
  (bind @false ?habitual)
  (if (is-object ?place)
      (then (for-each ?habit (every {@self /pres frequent ?place ?})
              (if (part-during ?habit.auxiliary ?span) (then (bind @true ?habitual) (break))))))
  (and (is-object ?place) (not ?habitual)
       (not (empty (knows-every ?who {@self ? ? /at ?place /during ?span})))))

; (link-motive ?who ?crime) - ?who holds a state of @self's toward the crime ?crime's victim: what
; would make him want it done.
(define-func link-motive (?who ?crime)
  (bind ?crime.target ?victim)
  (bind @false ?held)
  (if (is-object ?victim)
      (then (for-each ?fact (knows-every ?who {@self ? ?victim})
              (if (not (is-act ?fact)) (then (bind @true ?held) (break))))))
  ?held)

; (link-means ?who ?crime) - ?who holds a thing @self owns at the crime ?crime's spot in its hour.
(define-func link-means (?who ?crime)
  (bind (place-of ?crime) ?place)
  (bind (crime-span ?crime) ?span)
  (bind @false ?held)
  (if (is-object ?place)
      (then (for-each ?owned (every {@self /pres own ?})
              (bind ?owned.target ?thing)
              (if (or (not (empty (knows-every ?who {?thing ? ? /at ?place /during ?span})))
                      (not (empty (knows-every ?who {? ? ?thing /at ?place /during ?span}))))
                  (then (bind @true ?held) (break))))))
  ?held)

; (link-broken-story ?who) - a lie @self told ?who that ?who can contradict.
(define-func link-broken-story (?who)
  (bind @false ?broken)
  (for-each ?belief (lies-told ?who)
    (bind (lied-to ?belief ?who) ?line)
    (if (is-belief ?line)
        (then (for-each ?claim (said-clauses ?line.target)
                (if (contradicted ?claim ?who) (then (bind @true ?broken) (break))))))
    (if ?broken (then (break))))
  ?broken)

; (links-known ?who ?crime) - how many of the four links to the crime ?crime @self takes ?who to hold.
(define-func links-known (?who ?crime)
  (+ (flip (link-motive ?who ?crime) 1 0)
     (flip (link-means ?who ?crime) 1 0)
     (flip (link-opportunity ?who ?crime) 1 0)
     (flip (link-broken-story ?who) 1 0)))

; (pressed-by ?line ?crime) - the line ?line, said to @self, presses him on the crime ?crime: it asks him
; of the crime or of one of its links, or confronts him with one (RULED Marcus 2026-12-03). It names the
; victim (the act, or what he holds of him: motive) or the crime's spot, or what it asks or says is of
; him there or in the crime's hour (opportunity), of a thing of his (means), or of a place a lie he told
; its speaker put him (a broken story). A greeting, or a question of anything else, presses nothing.
(define-func pressed-by (?line ?crime)
  (bind ?line.target ?msg)
  (bind ?line.subject ?speaker)
  (bind (place-of ?crime) ?place)
  (bind (or (holds-item (said-persons ?msg) ?crime.target)
            (and (is-object ?place) (holds-item (said-places ?msg) ?place)))
        ?pressed)
  (if (not ?pressed)
      (then (for-each ?clause (line-clauses ?msg ?speaker)
              (if (pressing-clause ?clause ?crime ?speaker) (then (bind @true ?pressed) (break))))))
  ?pressed)

; (line-clauses ?msg ?speaker) - what the line ?msg ?speaker said asks or says, as clauses: a question's
; search (clausify), else the clause it asks after (asked-in); a statement's clauses (said-clauses).
(define-func line-clauses (?msg ?speaker)
  (cond
    (case (matches ?msg (qs ?..))
      (bind (msg-content ?msg ?speaker) ?question)
      (bind (clausify ?question) ?asked)
      (if (not (is-clause ?asked)) (then (bind (asked-in ?question) ?asked)))
      (flip (is-clause ?asked) [?asked] []))
    (else (said-clauses ?msg))))

; (pressing-clause ?clause ?crime ?speaker) - the clause ?clause is of @self at the crime ?crime's spot or
; in its hour, of a thing he owns, or at a place a lie he told ?speaker put him.
(define-func pressing-clause (?clause ?crime ?speaker)
  (bind (flip (is-object (place-of ?clause)) (place-of ?clause) @nothing) ?at)
  (bind (and (eq ?clause.subject @self)
             (or (and (is-object ?at) (eq ?at (place-of ?crime)))
                 (and (neq (start-time ?clause) ?) (> (within (start-time ?crime) (what-interval ?clause)) 0.0))))
        ?pressing)
  (for-each ?thing [?clause.subject ?clause.target]
    (if (and (is-object ?thing) (substantial (any {@self /pres own ?thing}))) (then (bind @true ?pressing))))
  (if (and (not ?pressing) (is-object ?at))
      (then (bind (lied-at ?at ?speaker) ?pressing)))
  ?pressing)

; (lied-at ?place ?who) - a lie @self told ?who put him at ?place.
(define-func lied-at (?place ?who)
  (bind @false ?put)
  (for-each ?belief (lies-told ?who)
    (bind (lied-to ?belief ?who) ?told)
    (if (is-belief ?told)
        (then (for-each ?claim (said-clauses ?told.target)
                (if (eq (place-of ?claim) ?place) (then (bind @true ?put) (break))))))
    (if ?put (then (break))))
  ?put)
