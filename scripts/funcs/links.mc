; ----------------------------------------------------------------------------
; links.mc - HOW CORNERED HE IS (Merlin docs/plans/deception_plan.md, "What makes knowledge
; incriminating", "Step 7, drafted"): what @self takes a man to know that, taken together, ties him or a
; thing of his to a crime of his - the four links the detective works by. Nothing is stored: each link is
; read off the who-knows table and the lies he told that man when it is asked.
;   MOTIVE      - a state of his toward the victim (the debt, the bond): "you owed Kerrigan eleven pounds".
;   MEANS       - a thing he owns, held tied both to him and to the crime (Marcus 2026-12-03, F8.3).
;   OPPORTUNITY - he himself at the crime's spot in its hour; weak, and no link, where his ordinary life
;                 takes him there then (his habit at the spot, Marcus 2026-12-01).
;   A BROKEN STORY - a lie he told that man that the man can contradict (contradicted, funcs/lies.mc); a
;                 lie caught once stays a link to that man after (the LIED-TO entry stands).
; A claim his own memory says is false ties nothing: its entry matches none of his own beliefs.
; ----------------------------------------------------------------------------

; (crime-span ?crime) - the hour around the crime ?crime the links read: its interval, to now while he
; is still doing it, widened by the margin his whereabouts are kept secret for
; (k-exposes-whereabouts-hours, classify-secret-crime.mc).
(define-func crime-span (?crime)
  (bind (seconds k-exposes-whereabouts-hours h) ?margin)
  (bind (flip (eq (end-time ?crime) @ongoing) (time seconds) (end-time ?crime)) ?end)
  (interval (- (start-time ?crime) ?margin) (+ ?end ?margin)))

; (link-opportunity ?who ?crime) - ?who holds @self at the crime ?crime's spot in its hour, and no habit
; of his takes him there then.
(define-func link-opportunity (?who ?crime)
  (bind (place-of ?crime) ?place)
  (bind (crime-span ?crime) ?span)
  (bind @false ?habitual)
  (if (is-object ?place)
      (then (bind (substantial (any <frequents @self ?place ? (where (part-during @o.auxiliary ?span))>:@o)) ?habitual)))
  (and (is-object ?place) (not ?habitual)
       (not (empty (knows-every ?who {@self ? ? ? /(at ?place) /(during ?span) /maybe-during})))))

; (link-motive ?who ?crime) - ?who holds a state of @self's toward the crime ?crime's victim that
; would make him want it done (motive-state).
(define-func link-motive (?who ?crime)
  (bind ?crime.target ?victim)
  (bind @false ?held)
  (if (is-object ?victim)
      (then (for-each ?fact (knows-every ?who {@self ? ?victim})
              (if (motive-state ?fact) (then (bind @true ?held) (break))))))
  ?held)

; (motive-state ?fact) - the content relation ?fact, of a man toward another, is a state that could make him want
; the other harmed: a stance against him, a debt, a bond closer than knowing him. Knowing a man, and a
; stance toward him that is no stance against him, are no reason to harm him: they are what a shaded
; answer claims (shade-stance, funcs/lies.mc).
(define-func motive-state (?fact)
  (and (not (is-act ?fact))
       (neq ?fact.label acquaintance)
       (or (negative-stance ?fact.label) (not (stance-label ?fact.label)))))

; (stance-label ?label) - ?label is a stance, a signal verb of any sign.
(define-func stance-label (?label)
  (bind @false ?stance)
  (for-each-row signal-verbs /(neg0 ?neg0) /(neg1 ?neg1) /(pos0 ?pos0) /(pos1 ?pos1) /(pos2 ?pos2)
    (if (or (eq ?label ?neg0) (eq ?label ?neg1) (eq ?label ?pos0) (eq ?label ?pos1) (eq ?label ?pos2))
        (then (bind @true ?stance) (break))))
  ?stance)

; (link-means ?who ?crime) - ?who holds a thing @self owns tied both to him - a content relation of his with the
; thing its target: he owns it, put it, carried it - and to the crime ?crime (tied-to-crime). Either half
; alone is nothing: a knife that made the wound is no man's until he is known to own it.
(define-func link-means (?who ?crime)
  (bind @false ?held)
  (for-each ?owned (every <owns @self ?>:@o)
    (bind ?owned.target ?thing)
    (if (and (not (empty (knows-every ?who {@self ? ?thing})))
             (tied-to-crime ?who ?thing ?crime))
        (then (bind @true ?held) (break))))
  ?held)

; (tied-to-crime ?who ?thing ?crime) - ?who holds the thing ?thing tied to the crime ?crime: at its spot
; in its hour, found at its spot after it where @self left it then (left-there) - a find told with no
; time, before the line, may be after it - or the thing that made the wound on its victim.
(define-func tied-to-crime (?who ?thing ?crime)
  (bind (place-of ?crime) ?place)
  (bind (crime-span ?crime) ?span)
  (bind (and (is-object ?place)
             (or (not (empty (knows-every ?who {?thing ? ? ? /(at ?place) /(during ?span)})))
                 (not (empty (knows-every ?who {? ? ?thing /(at ?place) /(during ?span)})))))
        ?tied)
  (if (and (not ?tied) (is-object ?place) (left-there ?thing ?place ?span))
      (then (for-each ?find (knows-every ?who {? FIND ?thing /(at ?place)})
              (bind (flip (unknown (start-time ?find)) (end-time ?find) (start-time ?find)) ?found)
              (if (>= ?found (start-time ?crime)) (then (bind @true ?tied) (break))))))
  (or ?tied
      (and (is-object ?crime.target) (not (empty (knows-every ?who {?thing made-wound ?crime.target ?}))))))

; (link-completed ?belief ?listener) - the crime of @self's whose means link ?belief, conceded to
; ?listener, bears out: a content relation of his with a thing he owns its target (link-means's first half), to a
; man who holds that thing tied to the crime - "this knife is yours" after "this knife made the wound"
; (Marcus 2026-12-03, ruling 4 (i)). His own claim of it is no link until it is conceded. @nothing for
; none.
(define-func link-completed (?belief ?listener)
  (bind ?belief.target ?thing)
  (bind @nothing ?completed)
  (if (and (is-object ?listener) (is-object ?belief.subject) (eq ?belief.subject @self) (is-object ?thing)
           (substantial (any <owns @self ?thing>)))
      (then (bind (pick (bind (any /most-substantial <ever-crime @self ? (where (tied-to-crime ?listener ?thing @o))>:@o)
                              ?lc-crime)
                        /(substantial-pick ?lc-crime) /(else-pick @nothing))
                  ?completed)))
  ?completed)

; (link-share ?belief ?listener) - what ?listener taking in ?belief costs @self in the link it completes
; to a crime of his (link-completed): the share of that crime's exposure one of the k-crime-links links
; carries; nothing when it completes none.
(define-func link-share (?belief ?listener)
  (bind (link-completed ?belief ?listener) ?crime)
  (cond (case (substantial ?crime) (/ (crime-exposure ?crime ?listener) k-crime-links))
        (else 0.0)))

; (crime-behind ?belief ?audience) - the crime telling the belief ?belief costs @self for: the one it is
; kept for (crime-root), else one it completes a link to for one of those ?audience reaches.
(define-func crime-behind (?belief ?audience)
  (bind (crime-root ?belief) ?crime)
  (if (unsubstantial ?crime)
      (then (for-each ?listener (hearers-of ?audience)
              (bind (link-completed ?belief ?listener) ?crime)
              (if (substantial ?crime) (then (break))))))
  ?crime)

; (left-there ?thing ?place ?span) - @self's own memory has him put the thing ?thing down at ?place in
; ?span, and no act of his on it since: where it was found after is where he left it.
(define-func left-there (?thing ?place ?span)
  (bind (any /most-substantial {@self put ?thing ? /(at ?place) /(during ?span) /ever}) ?put)
  (bind (is-belief ?put) ?left)
  (if ?left
      (then (for-each ?since (every <ever-held @self ? ?thing>:@o)
              (if (and (is-act ?since) (> (start-time ?since) (end-time ?put)))
                  (then (bind @false ?left) (break))))))
  ?left)

; (link-broken-story ?who) - a lie @self told ?who that ?who can contradict.
(define-func link-broken-story (?who)
  (bind @false ?broken)
  (for-each ?belief (lies-told ?who)
    (bind (lied-to ?belief ?who) ?line)
    (if (is-belief ?line)
        (then (for-each ?claim (said-content-relations ?line.target)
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
      (then (for-each ?content-relation (line-content-relations ?line)
              (if (pressing-content-relation ?content-relation ?crime ?speaker) (then (bind @true ?pressed) (break))))))
  ?pressed)

; (line-content-relations ?line) - what the line ?line asks or says, as content relations: a question's search (as-content-relation),
; else the content relation it asks after (asked-in); a statement's claims as @self took them in (told-claims).
(define-func line-content-relations (?line)
  (bind ?line.target ?msg)
  (cond
    (case (matches ?msg (qs ?..))
      (bind (msg-content ?msg ?line.subject) ?question)
      (bind (as-content-relation ?question) ?asked)
      (if (not (is-content-relation ?asked)) (then (bind (asked-in ?question) ?asked)))
      (flip (is-content-relation ?asked) [?asked] []))
    (else (told-claims ?line))))

; (told-claims ?line) - what @self took in from the statement ?line, its men and things his own, of the
; content relations it says (said-content-relations: "Joseph Lane knows you were not at the Red Lion" says that he was not)
; and its descriptions say of what they name (described-content-relations: "your knife" says it is his): the
; beliefs they were adopted as, else, for a claim he held false and so holds no belief of
; (hold-false, funcs/speech.mc), the fact as he takes its speaker to know it by the line (set-heard).
(define-func told-claims (?line)
  (bind [] ?claims)
  (bind [] ?labels)
  (for-each ?content-relation (concat (said-content-relations ?line.target) (described-content-relations ?line.target))
    (bind ?content-relation.label ?label)
    (if (not (holds-item ?labels ?label))
        (then
          (bind (concat ?labels ?label) ?labels)
          (bind [] ?adopted)
          (if (not (is-chain-label ?label))
              (then (bind (concat (every <ever-held-from ? ?label ? ?line>:@o) (every {? ?label ? /not /ever /(sources ?line)}))
                          ?adopted)))
          (bind (concat ?claims (flip (empty ?adopted) (known-by-line ?line ?label) ?adopted)) ?claims))))
  ?claims)

; (known-by-line ?line ?label) - the facts under ?label @self takes the speaker of the heard line ?line
; to know by it.
(define-func known-by-line (?line ?label)
  (bind ?line.subject ?speaker)
  (bind [] ?known)
  (if (is-object ?speaker)
      (then (for-each ?fact (concat (knows-every ?speaker {? ?label ? /ever}) (knows-every ?speaker {? ?label ? /not /ever}))
              (if (eq (knows /why ?speaker ?fact) ?line) (then (bind (concat ?known ?fact) ?known))))))
  ?known)

; (pressing-content-relation ?content-relation ?crime ?speaker) - the content relation ?content-relation is of @self at the crime ?crime's spot or
; in its hour, of a thing he owns, or at a place a lie he told ?speaker put him.
(define-func pressing-content-relation (?content-relation ?crime ?speaker)
  (bind (flip (is-object (place-of ?content-relation)) (place-of ?content-relation) @nothing) ?at)
  (bind (and (is-object ?content-relation.subject) (eq ?content-relation.subject @self)
             (or (and (is-object ?at) (eq ?at (place-of ?crime)))
                 (and (neq (start-time ?content-relation) ?) (> (within (start-time ?crime) (what-interval ?content-relation)) 0.0))))
        ?pressing)
  (for-each ?thing [?content-relation.subject ?content-relation.target]
    (if (and (is-object ?thing) (substantial (any <owns @self ?thing>))) (then (bind @true ?pressing))))
  (if (and (not ?pressing) (is-object ?at))
      (then (bind (lied-at ?at ?speaker) ?pressing)))
  ?pressing)

; (lied-at ?place ?who) - a lie @self told ?who put him at ?place.
(define-func lied-at (?place ?who)
  (bind @false ?put)
  (for-each ?belief (lies-told ?who)
    (bind (lied-to ?belief ?who) ?told)
    (if (is-belief ?told)
        (then (for-each ?claim (said-content-relations ?told.target)
                (if (eq (place-of ?claim) ?place) (then (bind @true ?put) (break))))))
    (if ?put (then (break))))
  ?put)
