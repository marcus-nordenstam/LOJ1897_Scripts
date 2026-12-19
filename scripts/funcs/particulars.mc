; ----------------------------------------------------------------------------
; particulars - the kinds a man meets: a drink he takes, a dish he eats, a book he reads.
;
; An ACQUIRED TASTE: each meeting moves his warmth toward the kind by the rule (feel-stance) - the
; particular's population base, bent by the trait-affect rows of category taste and by his class -
; and the favourite of a category is classified off those feelings.
; A SENSITIVITY: a love or hate of a kind he holds from the start, {@self fondness|aversion <kind>}
; - drawn at birth (thinks/born-fondness-think.mc, born-aversion-think.mc) or his temperament's (a pet peeve,
; thinks/classify/classify-pet-peeves.mc). It never moves; meeting its kind is felt at once as an
; emotion caused by the meeting and by the sensitivity itself: delight or disgust at his own, anger
; at another man doing it.
; ----------------------------------------------------------------------------

; Each category's particulars, how a man of average traits takes to each, and its weight when one
; is drawn: a birth's arbitrary love or hate, a study's shelf.
(define-table drink-particulars (fields particular base draw)
  (record beer      0.4 1)
  (record porter    0.2 1)
  (record gin       0.1 1)
  (record whisky    0.2 1)
  (record claret    0.3 1)
  (record tea-drink 0.4 1)
  (record coffee    0.2 1)
  (record lemonade  0.2 1))

(define-table food-particulars (fields particular base draw)
  (record roast-beef 0.5 1)
  (record mutton 0.3 1)
  (record pie 0.4 1)
  (record fish 0.2 1)
  (record oyster 0.1 1)
  (record curry 0.0 1)
  (record pickles 0.1 1)
  (record pudding 0.4 1)
  (record bread 0.3 1)
  (record cheese-food 0.3 1))

(define-table reading-particulars (fields particular base draw)
  (record sermon-book 0.2 1)
  (record romance-novel 0.2 1)
  (record adventure-novel 0.2 1)
  (record detective-novel 0.2 1)
  (record scientific-romance 0.2 1)
  (record penny-dreadful 0.2 1)
  (record poetry-book 0.2 1)
  (record almanac 0.2 1))

; What his class adds to meeting a particular.
(define-table particular-class (fields particular class felt)
  (record claret    upper   0.8)
  (record claret    middle  0.3)
  (record claret    lower  -0.3)
  (record gin       lower   0.4)
  (record gin       upper  -0.4)
  (record beer      lower   0.2)
  (record tea-drink upper   0.2)
  (record tea-drink middle  0.2)
  (record penny-dreadful lower 0.3)
  (record penny-dreadful upper -0.4)
  (record poetry-book upper 0.2)
  (record oyster upper 0.4)
  (record oyster lower -0.2))

; The chance a man is born with a fondness, and apart from it an aversion.
(define-const k-sensitivity-chance 0.3)

; The least warmth a particular is held at to be a favourite.
(define-const k-favourite-warmth-min 0.2)

; What a man feels on meeting ?kind.
(define-func particular-felt (?kind)
  (bind 0.0 ?base)
  (if (table-match drink-particulars particular ?kind base ?drink-base)
      (then (bind ?drink-base ?base)))
  (if (table-match reading-particulars particular ?kind base ?reading-base)
      (then (bind ?reading-base ?base)))
  (if (table-match food-particulars particular ?kind base ?food-base)
      (then (bind ?food-base ?base)))
  (bind (trait-bent ?kind taste ?base) ?felt)
  (any {@self class-situation ?class=@nothing})
  (if (and (substantial ?class) (table-match particular-class particular ?kind class ?class felt ?class-felt))
      (then (bind (+ ?felt ?class-felt) ?felt)))
  ?felt)

; How strongly the feeling a sensitivity sets off is felt, and for how many hours.
(define-const k-sensitivity-weight 0.4)
(define-const k-sensitivity-delight-hours 6)
(define-const k-sensitivity-disgust-hours 12)
(define-const k-sensitivity-anger-hours 24)

; The ?label (fondness or aversion) @self holds toward ?kind or a kind it is a kind of, or @nothing.
(define-func sensitivity-to (?label ?kind)
  (bind @nothing ?held)
  (for-each ?sensitivity (every {@self ?label ?})
    (if (is-a ?kind ?sensitivity.target)
        (then (bind ?sensitivity ?held) (break))))
  ?held)

; @self meets ?kind in his own ?act: his taste for it moves, and a sensitivity he holds toward it is
; felt at once - delight or disgust, caused by the act and by the sensitivity.
(define-func meet-particular (?kind ?act)
  (feel-stance ?kind warmth (particular-felt ?kind) ?act)
  (bind (sensitivity-to fondness ?kind) ?fond)
  (if (substantial ?fond)
      (then (feel joy ?act k-sensitivity-weight @false k-sensitivity-delight-hours @nothing ?act ?fond)))
  (bind (sensitivity-to aversion ?kind) ?averse)
  (if (substantial ?averse)
      (then (feel disgust ?act k-sensitivity-weight @false k-sensitivity-disgust-hours @nothing ?act ?averse))))

; @self sees ?doer at ?act on a thing of ?kind: an aversion he holds toward it angers him at ?doer,
; caused by the act and by the aversion - his pet peeve.
(define-func witness-aversion (?doer ?kind ?act)
  (bind (sensitivity-to aversion ?kind) ?averse)
  (if (substantial ?averse)
      (then (feel anger ?doer k-sensitivity-weight @false k-sensitivity-anger-hours @nothing ?act ?averse))))

; One particular of any category, a category as likely as another.
(define-func draw-particular ()
  (random-int 0 2): ?category
  (table-sample-weighted (cond (case (= ?category 0) drink-particulars)
                               (case (= ?category 1) reading-particulars)
                               (else food-particulars))
                         particular draw))

; ?glass is filled with ?drink: a fluid of that kind, the glass's size, that the glass grips
; (drink.ms2's control).
(define-func fill-glass (?glass ?drink)
  (create-entity ?drink (spatial ?glass bounds /env) /fit): ?fluid
  (spatial-write ?fluid gripped-by ?glass /env))

; The bar-room of ?pub, or @nothing.
(define-func what-bar-room (?pub)
  (bind @nothing ?bar)
  (for-each ?room (spatial (premises-place ?pub) rooms /env)
    (if (is-a ?room bar-room)
        (then (bind ?room ?bar) (break))))
  ?bar)

; THE BAR'S STOCK: the glasses each bar-room is authored with, standing full, in place of a
; bartender's service - a man takes one and drinks it. Filled with the town, and every night again
; where a glass stands empty.
(define-func /nightly restock-bars ()
  (for-each ?pub (env-entities pub-building)
    (what-bar-room ?pub): ?bar
    (if (substantial ?bar)
        (then
          (for-each ?glass (spatial ?bar contents drinking-glass /env)
            (if (and (empty (spatial ?glass grip /env)) (unsubstantial (spatial ?glass gripped-by /env)))
                (then (fill-glass ?glass (table-sample-weighted drink-particulars particular draw)))))))))

; THE VENUE'S KITCHEN: each pub's bar-room keeps a food pile of the day's dish and a till its diners
; pay into, in place of a landlord's service - filled with the town, and every night again. Its dishes
; are drawn from a stream of their own, so stocking the pubs changes no other draw in the town.
(define-const k-venue-servings 20)

(define-func /nightly restock-venues ()
  (rng-stream venues)
  (for-each ?pub (env-entities pub-building)
    (what-bar-room ?pub): ?bar
    (if (substantial ?bar)
        (then
          (bind @nothing ?larder)
          (bind @nothing ?till)
          (for-each ?pile (spatial ?bar contents pile /env)
            (if (attr-is ?pile content-kind food) (then (bind ?pile ?larder)))
            (if (attr-is ?pile content-kind coin) (then (bind ?pile ?till))))
          (if (unsubstantial ?larder)
              (then (create-entity pile ?bar): ?larder
                    (set-attr ?larder content-kind food)))
          (set-attr ?larder count k-venue-servings)
          (set-attr ?larder dish (table-sample-weighted food-particulars particular draw))
          (if (unsubstantial ?till)
              (then (create-entity pile ?bar): ?till
                    (set-attr ?till content-kind coin)
                    (set-attr ?till count 0)))))))

; How strongly @self is drawn to ?drink-kind at the bar: his warmth toward it, and an alcoholic
; drink the more for a craving.
(define-const k-drink-appeal-floor 0.1)
