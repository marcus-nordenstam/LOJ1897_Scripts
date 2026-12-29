; ----------------------------------------------------------------------------
; eat ?meal ?place - the unified meal task (breakfast / lunch / supper, incl. eating out),
; proposed by the meal drivers (drivers/meals-driver.mc). The act-belief
; {@self eat <meal> <place>} IS the episodic meal memory. It is the own act of the meal he eats at,
; which the meal driver names when it proposes it (/(activity (meal-at ..)), funcs/table-meals.mc): his
; household's at home, else the one at the table he eats at. It
; holds his legs while it runs: whatever would walk him off takes him from his meal, and competes with it.
; Away from the place he walks there, while he can pay for it; at the place:
;   serve       - a portion served off the place's larder (a home's kitchen pile, a pub's
;                 bar-room pile), bought first into its till where the meal is bought out;
;   pack lunch  - at breakfast a man with a job serves a second portion and stows it, his
;                 lunch at work;
;   eat         - the portion in his hand, or at lunch away from home the one he carried, is
;                 eaten bite by bite (EAT), the first at once and each next one k-bite-pace-minutes
;                 after the last ended (last-bite-of), portion after portion while he is hungry;
;   table_hours - now and then re-air the house's mealtimes to everyone at the home table.
; ----------------------------------------------------------------------------


(task {@self eat ?meal ?place}:?eat
  (try-again-after 30 min)
  (belief-timeout 1 h)
  (holds legs-motor)
  (construed-act sensual-act social-act)
  (tar meal)
  (aux ^structure|^space)
  (success-cond (none {@self satiety hungry|famished}))
  (and
    (try
      (belief (not (at-meal-place ?place))
              (eat-affordable ?meal ?place)
              (meal-to-be-had ?meal ?place))
      (effects (maintain-proposal {@self enter-room ?place})))
    ; His meal: the portion to hand, eaten bite after bite until it is gone (EAT is one bite).
    (try
      (belief (at-meal-place ?place)
              (substantial (meal-portion ?meal ?place))
              (not (packs-lunch ?meal)))
      (bind ?last-bite (last-bite-of ?eat))
      (when (or (unsubstantial ?last-bite) (passed (* 60.0 k-bite-pace-minutes) ?last-bite)))
      (bind ?food (meal-portion ?meal ?place))
      (declare-utility (meal-utility ?meal))
      (effects (maintain-proposal {@self EAT ?food 0} /repeat)))
    ; At breakfast the portion to hand is his lunch to take, stowed.
    (try
      (belief (at-meal-place ?place)
              (substantial (meal-portion ?meal ?place))
              (packs-lunch ?meal))
      (bind ?lunch (meal-portion ?meal ?place))
      (declare-utility (meal-utility ?meal))
      (effects (maintain-proposal {@self STOW ?lunch})))
    (sequence
      (belief (at-meal-place ?place) (unsubstantial (meal-portion ?meal ?place)))
      (declare-utility (meal-utility ?meal))
      (stage
        (bind ?till (meal-till ?place))
        (effects
          (if (and (meal-unpaid ?meal ?place ?eat) (substantial ?till)
                   (not (spatial @self can-reach ?till /env))
                   (not (spatial @self space (meal-larder-room ?place))))
              (then (maintain-proposal {@self enter-room (meal-larder-room ?place)})))))
      (stage
        (bind ?stance (flip (and (meal-unpaid ?meal ?place ?eat) (substantial ?till)
                                 (not (spatial @self can-reach ?till /env)))
                            (claim (what-stand-spot-in-reach ?till))
                            @nothing))
        (effects
          (if (is-spot ?stance) (then (maintain-proposal {@self go-to ?stance on-spot})))))
      (stage
        (effects
          (if (and (meal-unpaid ?meal ?place ?eat) (unsubstantial (coin-pile-in-hand @self)))
              (then (maintain-proposal {@self unpocket-coins (price ?meal ?place)})))))
      (stage
        (bind ?till (meal-till ?place))
        (bind ?counted (coin-pile-in-hand @self))
        (effects
          (if (and (meal-unpaid ?meal ?place ?eat) (substantial ?counted) (substantial ?till))
              (then (maintain-proposal {@self PILE-TRANSFER ?counted ?till})))))
      (stage
        (role ?larder ^pile {?larder content-kind food} {?larder count >0}
                      (= (spatial ?larder space) (meal-larder-room ?place))
                      (select (policy first-match))
          (effects
            (if (and (not (spatial @self can-reach ?larder /env))
                     (not (spatial @self space (meal-larder-room ?place))))
                (then (maintain-proposal {@self enter-room (meal-larder-room ?place)}))))))
      (stage
        (bind ?larder-stance (flip (spatial @self can-reach ?larder /env)
                                   @nothing
                                   (claim (what-stand-spot-in-reach ?larder))))
        (effects
          (if (is-spot ?larder-stance) (then (maintain-proposal {@self go-to ?larder-stance on-spot})))))
      (stage
        (effects
          (if (substantial (any {?larder count >0}))
              (then (maintain-proposal {@self SERVE ?larder (free-hand)}))))))
    (try
      (role ?home {@self home ?home}
        (belief -{@self SAY (msg {^breakfast held-on ?} {^lunch held-on ?} {^supper held-on ?}) ? /succ /(caused-by ?eat)}
          (belief (= ?place ?home) (at-meal-place ?place))
          (chance 0.25)
          (effects
            (any /most-substantial <occasion-at breakfast ?home>): ?breakfast
            (any /most-substantial <occasion-at lunch ?home>): ?lunch
            (any /most-substantial <occasion-at supper ?home>): ?supper
            (any /most-substantial <when ?breakfast>): ?breakfast-held
            (any /most-substantial <when ?lunch>): ?lunch-held
            (any /most-substantial <when ?supper>): ?supper-held
            (if (and (substantial ?breakfast-held) (substantial ?lunch-held) (substantial ?supper-held))
                (then (maintain-intent
                        {@self intent {@self SAY (msg /utterable {?breakfast held-on ?breakfast-held}
                                                  {?lunch held-on ?lunch-held}
                                                  {?supper held-on ?supper-held}) _}})))))))))

; (meal-utility ?meal) - what eating ?meal is worth to him, by its kind.
(define-func /inline meal-utility (?meal)
  (switch (kind ?meal)
    (on breakfast 820)
    (on lunch     850)
    (else             780)))

; At the meal's place: in its building, or in its room for a meal taken in one.
(define-func at-meal-place (?place)
  (or (spatial @self building ?place) (spatial @self space ?place)))

; The room a meal at ?place is served from: a venue's bar-room, a home's kitchen.
(define-func meal-larder-room (?place)
  (flip (eat-dining-out ?place) (spatial ?place room bar-room) (spatial ?place room kitchen)))

; The till a meal bought out at ?place is paid into, as @self knows it: the coin pile in its larder
; room that no hand holds; @nothing.
(define-func meal-till (?place)
  (bind ?till @nothing)
  (for-each ?pile (tolerate (spatial (meal-larder-room ?place) contents pile))
    (if (and (substantial (any <of-coin ?pile>)) (unknown (spatial ?pile gripped-by)))
        (then (bind ?till ?pile) (break))))
  ?till)

; A meal bought out at ?place and not yet paid into its till by the eat task ?eat.
(define-func meal-unpaid (?meal ?place ?eat)
  (and (eat-dining-out ?place)
       (unsubstantial (any {@self PILE-TRANSFER ? ? /succ /(caused-by ?eat)}))))

; A food item (never a pile) in one of @self's hands, or @nothing.
(define-func portion-in-hand ()
  (bind ?portion @nothing)
  (for-each ?hand [(spatial @self right-hand) (spatial @self left-hand)]
    (for-each ?held (tolerate (spatial ?hand grip))
      (if (and (is-a ?held food) (not (is-a ?held pile)))
          (then (bind ?portion ?held) (break)))))
  ?portion)

; The portion @self has for ?meal at ?place: the one in his hand, or at lunch away from home the one
; he carried there; @nothing.
(define-func meal-portion (?meal ?place)
  (bind ?held (portion-in-hand))
  (cond (case (substantial ?held) ?held)
        (case (and (is-a ?meal lunch) (unsubstantial (any {@self home ?place}))) (stowed-portion))
        (else @nothing)))

; A meal is to be had at ?place: a portion to hand - his own, or a lunch to take - or a larder room
; there to serve one from.
(define-func meal-to-be-had (?meal ?place)
  (or (substantial (meal-portion ?meal ?place))
      (packs-lunch ?meal)
      (substantial (meal-larder-room ?place))))

; At breakfast a man with a job, carrying no lunch, serves himself one to take.
(define-func packs-lunch (?meal)
  (and (is-a ?meal breakfast)
       (substantial (any {@self job ?}))
       (unsubstantial (stowed-portion))))

; How long a man eating leaves between one bite and the next.
(define-const k-bite-pace-minutes 5.0)

; (last-bite-of ?eat) - the last bite he ate at the meal ?eat, @nothing before the first.
(define-func last-bite-of (?eat)
  (bind ?bite (any /most-substantial <last-ate @self ? ?>:@o))
  (flip (and (is-belief ?bite) (>= (start-time ?bite) (start-time ?eat))) ?bite @nothing))
