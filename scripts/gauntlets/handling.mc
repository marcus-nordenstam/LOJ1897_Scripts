; ----------------------------------------------------------------------------
; handling - getting, putting and giving things, at both LODs. Each scenario seeds men into the
; states the corpus's own drivers key on; nothing here proposes (mlint gauntlet-purity). The funcs
; are written once here; handling-jump.mc runs them under the jump clock, handling-real.mc under
; the real clock, presented round the outbid drinker in the first pub.
;
;   outbid      - pub A: a drinker holds a full glass just inside its open front door; a friend he knows
;                 for a detective, who wonders what he wants of life, hails him from the street to ask.
;                 A hail from outside the pub is no part of it: the officer's hail is taken up, outbids
;                 his go-drink, and its closing sets the glass down. A hail from a fellow customer would
;                 be part of the pub's shift, and he would talk over his drink.
;   full-hands  - pub A: a drinker with a book in each hand. go-drink ensures a free hand before
;                 it fetches, so he never gets or takes a glass.
;   one-glass   - pub B: two drinkers, one full glass left in the bar-room. One drinks it; the
;                 other never holds it, and neither is left holding a glass.
;   full-tables - pub C: every table-top of the bar-room is full, and a drinker holds an empty
;                 glass. He sets it down on the floor.
;   on-his-way  - a man who owes another money has called on him at home to pay him, as the creditor's
;                 shift across the town calls him: "Your money" - the creditor stops for it, takes it,
;                 and then sets out for his shift (Merlin docs/plans/talk_and_top_task_design.md section 3).
;   clean-give  - before pub C: the same debt, the payee at hand and free. The coins change hands.
;   laden-give  - before pub C: the same debt, the payee a book in each hand. He sets one down to
;                 take the coins.
; ----------------------------------------------------------------------------

(include "talk/talk.mc")

; The first room of the home ?home a man can stand in beside another: no staircase.
(define-func (handling-home-room ?home)
  (bind ?found @nothing)
  (for-each ?room (spatial ?home rooms /env)
    (if (not (is-a ?room staircase))
        (then (bind ?found ?room) (break))))
  (check (substantial ?found))
  ?found)

; ?man stands in ?room, anywhere on its floor.
(define-func (handling-stand-in ?man ?room)
  (relocate ?man (find-spot ?man /(on-floor-of ?room))))

; ?man stands in ?room, as near ?other as he can.
(define-func (handling-stand-by ?man ?other ?room)
  (relocate ?man (find-spot ?man /(on-floor-of ?room) /(near ?other))))

; ?thing is in ?man's ?hand, and he knows it.
(define-func (handling-hold ?man ?thing ?hand)
  (spatial-write ?thing gripped-by ?hand /env)
  (movement-teach ?man ?thing))

; A new drinking glass in ?man's right hand, holding a drink when ?full.
(define-func (handling-hand-glass ?man ?full)
  (create-entity drinking-glass (find-spot drinking-glass /(at-or-near ?man))): ?glass
  (if ?full
      (then (fill-glass ?glass (table-sample-weighted drink-particulars particular draw))))
  (handling-hold ?man ?glass (spatial ?man right-hand /env))
  (for-each ?drink (spatial ?glass grip /env)
    (movement-teach ?man ?drink))
  ?glass)

; A new almanac in ?man's ?hand.
(define-func (handling-hand-book ?man ?hand)
  (create-entity almanac (find-spot almanac /(at-or-near ?man))): ?book
  (handling-hold ?man ?book ?hand)
  ?book)

; A room of ?pub other than ?bar, preferably its back-office.
(define-func (handling-store ?pub ?bar)
  (bind ?rooms [])
  (for-each ?room (spatial ?pub rooms /env)
    (if (and (neq ?room ?bar) (has-standing-spot ?room)) (then (bind ?rooms (concat ?rooms ?room)))))
  (check (not (empty ?rooms)))
  (head (preferably ?rooms back-office)))

; Every glass in ?bar but one full one goes to ?store, so no restock refills it.
(define-func (handling-leave-one-glass ?bar ?store)
  (bind ?kept @nothing)
  (for-each ?glass (spatial ?bar contents drinking-glass /env)
    (if (and (unsubstantial ?kept) (substantial (spatial ?glass grip /env)))
        (then (bind ?kept ?glass))
        (else (relocate ?glass (find-spot ?glass /(on-floor-of ?store))))))
  (check (substantial ?kept))
  ?kept)

; Every table-top in ?room is covered with almanacs until no free spot is left on it.
(define-func (handling-cover-tops ?room)
  (for-each ?surface (spatial ?room contents furniture /env)
    (if (or (is-a ?surface table) (is-a ?surface counter) (is-a ?surface writing-desk))
        (then
          (repeat 400
            (find-spot almanac /(on-top-of ?surface)): ?spot
            (if (not (is-spot ?spot)) (then (break)))
            (create-entity almanac ?spot))))))

; The days a debt's threat gives from bring-up: it outlasts the run, so none falls due inside it.
(define-const k-handling-debt-days 60)

; The coins a debt is, and the debts' worth a debtor carries: enough that paying costs him less than
; the exposure threatened.
(define-const k-handling-debt-coins 20)
(define-const k-handling-purse-debts 10)

; ?payer holds he owes ?payee money - ?payee threatened him - and carries the coins to pay. The
; window and deadline of the threat, for ?payee's own copy.
(define-func (handling-owe-held ?payer ?payee)
  (pile-add (attr ?payer carrying-cash-pile) (* k-handling-purse-debts k-handling-debt-coins))
  (bind ?told (time seconds))
  (bind ?deadline (day-interval (+ ?told (seconds k-handling-debt-days d))))
  (bind ?window (between ?told ?deadline))
  (enter-mind ?payer)
  (observe /omniscient ?payee): ?creditor
  (begin-belief {?creditor terms @self (consequence -{@self pay ?creditor <a-coin-pile k-handling-debt-coins> /succ /(during ?window)} {?creditor expose @self} ?deadline)})
  (exit-mind)
  [?window ?deadline])

; ?payer owes ?payee money: ?payee has threatened him, both hold the threat, and he carries the
; coins to pay.
(define-func (handling-owe ?payer ?payee)
  (handling-owe-held ?payer ?payee): ?terms
  (nth 0 ?terms): ?window
  (nth 1 ?terms): ?deadline
  (enter-mind ?payee)
  (observe /omniscient ?payer): ?debtor
  (begin-belief {@self terms ?debtor (consequence -{?debtor pay @self <a-coin-pile k-handling-debt-coins> /succ /(during ?window)} {@self expose ?debtor} ?deadline)})
  (exit-mind))

; Whether ?man still holds a threat over anyone.
(define-func (handling-threatens ?man)
  (enter-mind ?man)
  (substantial (any {@self terms ? ?})): ?threatens
  (exit-mind)
  ?threatens)

; ?man failed to take a coin pile: a take of his that failed, of a pile, as he remembers it - not a glass he
; reached for at the bar after.
(define-func (handling-failed-taking-coins ?man)
  (enter-mind ?man)
  (bind ?hftc-failed @false)
  (for-each ?take (every {@self take ? /fail /ever})
    (if (is-a ?take.target pile)
        (then (bind ?hftc-failed @true) (break))))
  (exit-mind)
  ?hftc-failed)

; ?man set out for his shift once he had taken his money: a set-out of his began after his receive ended.
(define-func (handling-set-out-after-taking ?man)
  (enter-mind ?man)
  (any /most-substantial {@self receive ? /succ /ever}): ?receive
  (bind ?went @false)
  (if (is-belief ?receive)
      (then
        (for-each ?set-out (every {@self enter-room-kind ? ? /ever})
          (if (>= (start-time ?set-out) (end-time ?receive))
              (then (bind ?went @true) (break))))))
  (exit-mind)
  ?went)

; ?man works at ?premises, known by its address, from the start of each day: he sets out as it begins.
(define-func (handling-employ ?man ?premises)
  (attr ?premises address): ?address
  (enter-mind ?man)
  (o org [n Handling Works]): ?org
  (begin-belief {?org name [n Handling Works]})
  (begin-belief {?org workplace ?address})
  (o job {org ?org}): ?job
  (begin-belief {?job org ?org})
  (begin-belief {@self job ?job})
  (begin-belief {?job working-hours (weekly [sunday monday tuesday wednesday thursday friday saturday] #6:00 #23:00)})
  (exit-mind))

(define-func (handling-startup)
  (seed-property)
  (nth 0 (env-entities pub-building)): ?pub-a
  (nth 1 (env-entities pub-building)): ?pub-b
  (nth 2 (env-entities pub-building)): ?pub-c
  (what-bar-room ?pub-a): ?bar-a
  (what-bar-room ?pub-b): ?bar-b
  (what-bar-room ?pub-c): ?bar-c
  (spatial ?pub-a space /env): ?town-a
  (spatial ?pub-b space /env): ?town-b
  (spatial ?pub-c space /env): ?town-c
  (spatial (spatial ?bar-a building /env) space /env): ?street-a

  (movement-nth-home ?town-a 0): ?outbid-home
  (make-human ?outbid-home lower male): ?outbid
  (story-cast outbid ?outbid)
  (movement-open-doors ?pub-a)
  (movement-stand-inside-door ?outbid ?pub-a ?street-a)
  (story-cast outbid-glass (handling-hand-glass ?outbid @true))
  (movement-nth-home ?town-a 1): ?hailer-home
  (make-human ?hailer-home lower male): ?hailer
  (story-cast hailer ?hailer)
  (handling-stand-in ?hailer ?bar-a)

  (movement-nth-home ?town-a 2): ?full-hands-home
  (make-human ?full-hands-home lower male): ?full-hands
  (story-cast full-hands ?full-hands)
  (handling-stand-in ?full-hands ?bar-a)
  (handling-hand-book ?full-hands (spatial ?full-hands right-hand /env))
  (handling-hand-book ?full-hands (spatial ?full-hands left-hand /env))

  (story-cast one-glass (handling-leave-one-glass ?bar-b (handling-store ?pub-b ?bar-b)))
  (movement-nth-home ?town-b 0): ?first-home
  (make-human ?first-home lower male): ?first-drinker
  (story-cast first-drinker ?first-drinker)
  (handling-stand-in ?first-drinker ?bar-b)
  (movement-nth-home ?town-b 1): ?second-home
  (make-human ?second-home lower male): ?second-drinker
  (story-cast second-drinker ?second-drinker)
  (handling-stand-in ?second-drinker ?bar-b)

  (handling-cover-tops ?bar-c)
  (movement-nth-home ?town-c 0): ?full-tables-home
  (make-human ?full-tables-home lower male): ?full-tables
  (story-cast full-tables ?full-tables)
  (handling-stand-in ?full-tables ?bar-c)
  (story-cast empty-glass (handling-hand-glass ?full-tables @false))

  (spatial (spatial ?bar-c building /env) space /env): ?street-c
  (movement-nth-home ?town-c 1): ?payer-home
  (make-human ?payer-home lower male): ?payer
  (story-cast payer ?payer)
  (movement-stand-before-door ?payer ?pub-c ?street-c)
  (movement-nth-home ?town-c 2): ?payee-home
  (make-human ?payee-home lower male): ?payee
  (story-cast payee ?payee)
  (handling-stand-by ?payee ?payer ?street-c)

  (movement-nth-home ?town-c 3): ?laden-payer-home
  (make-human ?laden-payer-home lower male): ?laden-payer
  (story-cast laden-payer ?laden-payer)
  (movement-stand-before-door ?laden-payer ?pub-c ?street-c)
  (movement-nth-home ?town-c 4): ?laden-payee-home
  (make-human ?laden-payee-home lower male): ?laden-payee
  (story-cast laden-payee ?laden-payee)
  (handling-stand-by ?laden-payee ?laden-payer ?street-c)
  (handling-hand-book ?laden-payee (spatial ?laden-payee right-hand /env))
  (handling-hand-book ?laden-payee (spatial ?laden-payee left-hand /env))

  (movement-nth-home ?town-a 5): ?debtor-home
  (make-human ?debtor-home lower male): ?debtor
  (story-cast debtor ?debtor)
  (movement-stand-before-door ?debtor ?pub-a ?street-a)
  (movement-nth-home ?town-b 2): ?creditor-home
  (make-human ?creditor-home lower male): ?creditor
  (story-cast creditor ?creditor)
  (handling-stand-by ?creditor ?debtor ?street-a)
  (handling-employ ?creditor ?pub-a)

  (initialize-minds)
  (enter-mind ?hailer)
  (observe /omniscient ?outbid): ?friend
  (debug-befriend ?friend)
  (exit-mind)
  (talk-wonder-life-aim ?hailer ?outbid)
  (enter-mind ?outbid)
  (observe /omniscient ?hailer): ?officer
  (o detective): ?office
  (begin-belief {?officer job ?office})
  (exit-mind)
  (movement-stand-before-door ?hailer ?pub-a ?street-a)
  (handling-owe ?payer ?payee)
  (handling-owe ?laden-payer ?laden-payee)
  (handling-owe ?debtor ?creditor)
  (movement-teach ?creditor ?debtor)
  (handling-stand-in ?creditor (handling-home-room ?creditor-home))
  (handling-stand-by ?debtor ?creditor (handling-home-room ?creditor-home)))

(define-func (handling-validate)
  (story-cast outbid): ?outbid
  (expect (> (acts ?outbid go-drink interrupted) 0) "outbid: his go-drink was never outbid")
  (expect (> (acts ?outbid put succ) 0) "outbid: never set the glass down")
  (expect (unsubstantial (spatial (story-cast outbid-glass) gripped-by /env)) "outbid: the glass is still in a hand")

  (story-cast full-hands): ?full-hands
  (expect (= (acts ?full-hands get started) 0) "full-hands: went to get a glass with both hands full")
  (expect (= (acts ?full-hands take started) 0) "full-hands: tried to take a glass with both hands full")

  (story-cast first-drinker): ?first-drinker
  (story-cast second-drinker): ?second-drinker
  (expect (> (+ (acts ?first-drinker DRINK succ) (acts ?second-drinker DRINK succ)) 0) "one-glass: nobody drank the glass")
  (expect (unsubstantial (spatial (story-cast one-glass) gripped-by /env)) "one-glass: the glass is still in a hand")

  (story-cast full-tables): ?full-tables
  (expect (> (acts ?full-tables put succ) 0) "full-tables: never set the empty glass down")
  (expect (unsubstantial (spatial (story-cast empty-glass) gripped-by /env)) "full-tables: the empty glass is still in a hand")

  (story-cast payer): ?payer
  (story-cast payee): ?payee
  (expect (> (acts ?payer give succ) 0) "clean-give: the give never succeeded")
  (expect (> (acts ?payee receive succ) 0) "clean-give: the receive never succeeded")
  (expect (> (attr (attr ?payee carrying-cash-pile) count) 0) "clean-give: the payee carries no coins")
  (expect (not (handling-threatens ?payee)) "clean-give: the payee still holds the threat he was paid off")

  (story-cast laden-payee): ?laden-payee
  (expect (> (acts ?laden-payee put succ) 0) "laden-give: never set a book down")
  (expect (> (acts ?laden-payee receive succ) 0) "laden-give: the receive never succeeded")
  (expect (not (handling-failed-taking-coins ?laden-payee)) "laden-give: tried to take the coins with both hands full")
  (expect (> (attr (attr ?laden-payee carrying-cash-pile) count) 0) "laden-give: the payee carries no coins")
  (expect (not (handling-threatens ?laden-payee)) "laden-give: the payee still holds the threat he was paid off")

  (story-cast debtor): ?debtor
  (story-cast creditor): ?creditor
  (expect (> (acts ?debtor pay succ) 0) "on-his-way: the debtor never paid")
  (expect (= (acts ?debtor give fail) 0) "on-his-way: the give broke")
  (expect (> (acts ?creditor receive succ) 0) "on-his-way: the creditor never took his money")
  (expect (= (acts ?creditor turn-down started) 0) "on-his-way: the creditor turned his own money down")
  (expect (not (handling-threatens ?creditor)) "on-his-way: the creditor still holds the debt he was paid")
  (expect (handling-set-out-after-taking ?creditor) "on-his-way: the creditor never went on to his shift once he had his money")

  (if (real-clock)
      (then (expect (presented-lod ?outbid) "outbid: not presented under the real clock"))))
