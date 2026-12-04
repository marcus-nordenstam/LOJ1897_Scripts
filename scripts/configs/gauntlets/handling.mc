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
;   clean-give  - before pub C: a man who owes another money pays him, the payee at hand and free.
;                 The coins change hands.
;   laden-give  - before pub C: the same debt, the payee a book in each hand. He sets one down to
;                 take the coins.
; ----------------------------------------------------------------------------

(include "gauntlet-helpers.mc")
(include "talk/talk.mc")

; ?man stands in ?room, anywhere on its floor.
(define-func handling-stand-in (?man ?room)
  (relocate ?man (find-spot ?man [/on_floor_of ?room])))

; ?man stands in ?room, as near ?other as he can.
(define-func handling-stand-by (?man ?other ?room)
  (relocate ?man (find-spot ?man [/on_floor_of ?room] [/near ?other])))

; ?thing is in ?man's ?hand, and he knows it.
(define-func handling-hold (?man ?thing ?hand)
  (spatial-write ?thing gripped-by ?hand /env)
  (movement-teach ?man ?thing))

; A new drinking glass in ?man's right hand, holding a drink when ?full.
(define-func handling-hand-glass (?man ?full)
  (create-entity [k drinking-glass] (find-spot [k drinking-glass] [/at_or_near ?man])): ?glass
  (if ?full
      (then (fill-glass ?glass (table-sample-weighted drink_particulars particular draw))))
  (handling-hold ?man ?glass (spatial ?man right-hand /env))
  (for-each ?drink (spatial ?glass grip /env)
    (movement-teach ?man ?drink))
  ?glass)

; A new almanac in ?man's ?hand.
(define-func handling-hand-book (?man ?hand)
  (create-entity [k almanac] (find-spot [k almanac] [/at_or_near ?man])): ?book
  (handling-hold ?man ?book ?hand)
  ?book)

; Every glass in ?bar but one full one goes to ?store, so no restock refills it.
(define-func handling-leave-one-glass (?bar ?store)
  (bind @nothing ?kept)
  (for-each ?glass (spatial ?bar contents [k drinking-glass] /env)
    (if (and (unsubstantial ?kept) (substantial (spatial ?glass grip /env)))
        (then (bind ?glass ?kept))
        (else (relocate ?glass (find-spot ?glass [/on_floor_of ?store])))))
  (check (substantial ?kept))
  ?kept)

; Every table-top in ?room is covered with almanacs until no free spot is left on it.
(define-func handling-cover-tops (?room)
  (for-each ?surface (spatial ?room contents [k furniture] /env)
    (if (or (is-a ?surface [k table]) (is-a ?surface [k counter]) (is-a ?surface [k writing-desk]))
        (then
          (repeat 400
            (find-spot [k almanac] [/on_top_of ?surface]): ?spot
            (if (not (is-spot ?spot)) (then (break)))
            (create-entity [k almanac] ?spot))))))

; The days a debt's threat gives from bring-up: it outlasts the run, so none falls due inside it.
(define-const k-handling-debt-days 60)

; ?payer owes ?payee money: ?payee has threatened him, both hold the threat, and he carries the
; coins to pay.
(define-func handling-owe (?payer ?payee)
  (pile-add (attr ?payer carrying-cash-pile) (* 2 k-blackmail-coins))
  (bind (time seconds) ?told)
  (bind (day-interval (+ ?told (seconds k-handling-debt-days d))) ?deadline)
  (bind (between ?told ?deadline) ?window)
  (enter-mind ?payer)
  (observe ?payee): ?creditor
  (begin-belief {?creditor terms @self (consequence -{@self pay ?creditor /succ /during ?window} {?creditor expose @self} ?deadline)})
  (exit-mind)
  (enter-mind ?payee)
  (observe ?payer): ?debtor
  (begin-belief {@self terms ?debtor (consequence -{?debtor pay @self /succ /during ?window} {@self expose ?debtor} ?deadline)})
  (exit-mind))

; Whether ?man still holds a threat over anyone.
(define-func handling-threatens (?man)
  (enter-mind ?man)
  (substantial (any {@self terms ? ?})): ?threatens
  (exit-mind)
  ?threatens)

(define-func handling-startup ()
  (seed_property)
  (nth 0 (env-entities [k pub-building])): ?pub-a
  (nth 1 (env-entities [k pub-building])): ?pub-b
  (nth 2 (env-entities [k pub-building])): ?pub-c
  (what-bar-room ?pub-a): ?bar-a
  (what-bar-room ?pub-b): ?bar-b
  (what-bar-room ?pub-c): ?bar-c
  (spatial ?pub-a space /env): ?town-a
  (spatial ?pub-b space /env): ?town-b
  (spatial ?pub-c space /env): ?town-c
  (spatial (spatial ?bar-a building /env) space /env): ?street-a

  (movement-nth-home ?town-a 0): ?outbid-home
  (make-human ?outbid-home [k lower] [k male]): ?outbid
  (cast outbid ?outbid)
  (movement-open-doors ?pub-a)
  (movement-stand-inside-door ?outbid ?pub-a ?street-a)
  (cast outbid-glass (handling-hand-glass ?outbid @true))
  (movement-nth-home ?town-a 1): ?hailer-home
  (make-human ?hailer-home [k lower] [k male]): ?hailer
  (cast hailer ?hailer)
  (handling-stand-in ?hailer ?bar-a)

  (movement-nth-home ?town-a 2): ?full-hands-home
  (make-human ?full-hands-home [k lower] [k male]): ?full-hands
  (cast full-hands ?full-hands)
  (handling-stand-in ?full-hands ?bar-a)
  (handling-hand-book ?full-hands (spatial ?full-hands right-hand /env))
  (handling-hand-book ?full-hands (spatial ?full-hands left-hand /env))

  (cast one-glass (handling-leave-one-glass ?bar-b (head (spatial (premises-place ?pub-b) rooms [k back-office] /env))))
  (movement-nth-home ?town-b 0): ?first-home
  (make-human ?first-home [k lower] [k male]): ?first-drinker
  (cast first-drinker ?first-drinker)
  (handling-stand-in ?first-drinker ?bar-b)
  (movement-nth-home ?town-b 1): ?second-home
  (make-human ?second-home [k lower] [k male]): ?second-drinker
  (cast second-drinker ?second-drinker)
  (handling-stand-in ?second-drinker ?bar-b)

  (handling-cover-tops ?bar-c)
  (movement-nth-home ?town-c 0): ?full-tables-home
  (make-human ?full-tables-home [k lower] [k male]): ?full-tables
  (cast full-tables ?full-tables)
  (handling-stand-in ?full-tables ?bar-c)
  (cast empty-glass (handling-hand-glass ?full-tables @false))

  (spatial (spatial ?bar-c building /env) space /env): ?street-c
  (movement-nth-home ?town-c 1): ?payer-home
  (make-human ?payer-home [k lower] [k male]): ?payer
  (cast payer ?payer)
  (movement-stand-before-door ?payer ?pub-c ?street-c)
  (movement-nth-home ?town-c 2): ?payee-home
  (make-human ?payee-home [k lower] [k male]): ?payee
  (cast payee ?payee)
  (handling-stand-by ?payee ?payer ?street-c)

  (movement-nth-home ?town-c 3): ?laden-payer-home
  (make-human ?laden-payer-home [k lower] [k male]): ?laden-payer
  (cast laden-payer ?laden-payer)
  (movement-stand-before-door ?laden-payer ?pub-c ?street-c)
  (movement-nth-home ?town-c 4): ?laden-payee-home
  (make-human ?laden-payee-home [k lower] [k male]): ?laden-payee
  (cast laden-payee ?laden-payee)
  (handling-stand-by ?laden-payee ?laden-payer ?street-c)
  (handling-hand-book ?laden-payee (spatial ?laden-payee right-hand /env))
  (handling-hand-book ?laden-payee (spatial ?laden-payee left-hand /env))

  (initialize-minds)
  (enter-mind ?hailer)
  (observe ?outbid): ?friend
  (debug-befriend ?friend)
  (exit-mind)
  (talk-wonder-life-aim ?hailer ?outbid)
  (enter-mind ?outbid)
  (observe ?hailer): ?officer
  (o [k detective]): ?office
  (begin-belief {?officer job ?office})
  (exit-mind)
  (movement-stand-before-door ?hailer ?pub-a ?street-a)
  (handling-owe ?payer ?payee)
  (handling-owe ?laden-payer ?laden-payee))

(define-func handling-validate ()
  (cast outbid): ?outbid
  (expect (> (acts ?outbid go-drink interrupted) 0) "outbid: his go-drink was never outbid")
  (expect (> (acts ?outbid put succ) 0) "outbid: never set the glass down")
  (expect (unsubstantial (spatial (cast outbid-glass) gripped-by /env)) "outbid: the glass is still in a hand")

  (cast full-hands): ?full-hands
  (expect (= (acts ?full-hands get started) 0) "full-hands: went to get a glass with both hands full")
  (expect (= (acts ?full-hands take started) 0) "full-hands: tried to take a glass with both hands full")

  (cast first-drinker): ?first-drinker
  (cast second-drinker): ?second-drinker
  (expect (> (+ (acts ?first-drinker DRINK succ) (acts ?second-drinker DRINK succ)) 0) "one-glass: nobody drank the glass")
  (expect (unsubstantial (spatial (cast one-glass) gripped-by /env)) "one-glass: the glass is still in a hand")

  (cast full-tables): ?full-tables
  (expect (> (acts ?full-tables put succ) 0) "full-tables: never set the empty glass down")
  (expect (unsubstantial (spatial (cast empty-glass) gripped-by /env)) "full-tables: the empty glass is still in a hand")

  (cast payer): ?payer
  (cast payee): ?payee
  (expect (> (acts ?payer give succ) 0) "clean-give: the give never succeeded")
  (expect (> (acts ?payee receive succ) 0) "clean-give: the receive never succeeded")
  (expect (> (attr (attr ?payee carrying-cash-pile) count) 0) "clean-give: the payee carries no coins")
  (expect (not (handling-threatens ?payee)) "clean-give: the payee still holds the threat he was paid off")

  (cast laden-payee): ?laden-payee
  (expect (> (acts ?laden-payee put succ) 0) "laden-give: never set a book down")
  (expect (> (acts ?laden-payee receive succ) 0) "laden-give: the receive never succeeded")
  (expect (= (acts ?laden-payee take fail) 0) "laden-give: tried to take the coins with both hands full")
  (expect (> (attr (attr ?laden-payee carrying-cash-pile) count) 0) "laden-give: the payee carries no coins")
  (expect (not (handling-threatens ?laden-payee)) "laden-give: the payee still holds the threat he was paid off")

  (if (real-clock)
      (then (expect (presented-lod ?outbid) "outbid: not presented under the real clock"))))
