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
;                 after the last ended (bite-due), portion after portion while he is hungry;
;   table_hours - now and then re-air the house's mealtimes to everyone at the home table.
; ----------------------------------------------------------------------------


(task {@self eat ?meal ?place}:?eat
  (belief-timeout 1 h)
  (holds legs-motor)
  (construed-act sensual-act social-act)
  (tar meal)
  (aux ^structure|^space)
  (success-cond (none {@self satiety hungry|famished}))
  (and
    (try
      (when (and (not (at-meal-place ?place))
                 (eat-affordable ?meal ?place)
                 (meal-to-be-had ?meal ?place)))
      (effects (maintain-proposal {@self enter-room ?place})))
    ; His meal: the portion to hand, eaten bite after bite until it is gone (EAT is one bite).
    (try
      (when (and (at-meal-place ?place)
                 (substantial (meal-portion ?meal ?place))
                 (not (packs-lunch ?meal))
                 (bite-due ?eat)))
      (bind (meal-portion ?meal ?place) ?food)
      (declare-utility (meal-utility ?meal))
      (effects (maintain-proposal {@self EAT ?food 0} /repeat)))
    ; At breakfast the portion to hand is his lunch to take, stowed.
    (try
      (when (and (at-meal-place ?place)
                 (substantial (meal-portion ?meal ?place))
                 (packs-lunch ?meal)))
      (bind (meal-portion ?meal ?place) ?lunch)
      (declare-utility (meal-utility ?meal))
      (effects (maintain-proposal {@self STOW ?lunch})))
    (sequence
      (when (and (at-meal-place ?place) (unsubstantial (meal-portion ?meal ?place))))
      (declare-utility (meal-utility ?meal))
      (stage
        (bind (meal-till ?place) ?till)
        (bind (meal-larder-room ?place) ?room)
        (effects
          (if (and (meal-unpaid ?meal ?place ?eat) (substantial ?till) (not (spatial @self can-reach ?till /env)))
              (then
                (if (not (spatial @self space ?room))
                    (then (maintain-proposal {@self enter-room ?room}))
                    (else (bind (claim (what-stand-spot-in-reach ?till)) ?spot)
                          (if (is-spot ?spot) (then (maintain-proposal {@self go-to ?spot on-spot})))))))))
      (stage
        (effects
          (if (and (meal-unpaid ?meal ?place ?eat) (unsubstantial (coin-pile-in-hand @self)))
              (then (maintain-proposal {@self unpocket-coins (price ?meal ?place)})))))
      (stage
        (bind (meal-till ?place) ?till)
        (bind (coin-pile-in-hand @self) ?counted)
        (effects
          (if (and (meal-unpaid ?meal ?place ?eat) (substantial ?counted) (substantial ?till))
              (then (maintain-proposal {@self PILE-TRANSFER ?counted ?till})))))
      (stage
        (role ?larder ^pile {?larder content-kind food} {?larder count >0}
                      (= (spatial ?larder space) (meal-larder-room ?place))
                      (select (policy first-match))
          (bind (meal-larder-room ?place) ?room)
          (effects
            (if (not (spatial @self can-reach ?larder /env))
                (then
                  (if (not (spatial @self space ?room))
                      (then (maintain-proposal {@self enter-room ?room}))
                      (else (bind (claim (what-stand-spot-in-reach ?larder)) ?spot)
                            (if (is-spot ?spot) (then (maintain-proposal {@self go-to ?spot on-spot}))))))))))
      (stage
        (effects
          (if (substantial (any {?larder count >0}))
              (then (maintain-proposal {@self SERVE ?larder (free-hand)}))))))
    (try
      (role ?home {@self home ?home}
        (belief -{@self SAY (msg {^breakfast held-on ?} {^lunch held-on ?} {^supper held-on ?}) ? /succ /(caused-by ?eat)}
          (when (and (= ?place ?home) (at-meal-place ?place) (latch-eval (chance 0.25))))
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
  (bind @nothing ?till)
  (for-each ?pile (tolerate (spatial (meal-larder-room ?place) contents pile))
    (if (and (substantial (any <of-coin ?pile>)) (unknown (spatial ?pile gripped-by)))
        (then (bind ?pile ?till) (break))))
  ?till)

; A meal bought out at ?place and not yet paid into its till by the eat task ?eat.
(define-func meal-unpaid (?meal ?place ?eat)
  (and (eat-dining-out ?place)
       (unsubstantial (any {@self PILE-TRANSFER ? ? /succ /(caused-by ?eat)}))))

; A food item (never a pile) in one of @self's hands, or @nothing.
(define-func portion-in-hand ()
  (bind @nothing ?portion)
  (for-each ?hand [(spatial @self right-hand) (spatial @self left-hand)]
    (for-each ?held (tolerate (spatial ?hand grip))
      (if (and (is-a ?held food) (not (is-a ?held pile)))
          (then (bind ?held ?portion) (break)))))
  ?portion)

; The portion @self has for ?meal at ?place: the one in his hand, or at lunch away from home the one
; he carried there; @nothing.
(define-func meal-portion (?meal ?place)
  (bind (portion-in-hand) ?held)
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

; (bite-due ?eat) - his next bite of the meal ?eat is due: the first at once, each next one
; k-bite-pace-minutes after the last bite he ate at it ended. A (passed ..), so the bite comes on time.
(define-func bite-due (?eat)
  (bind (any /most-substantial <last-ate @self ? ?>:@o) ?bite)
  (bind (and (is-belief ?bite) (>= (start-time ?bite) (start-time ?eat))) ?bitten)
  (passed (flip ?bitten (* 60.0 k-bite-pace-minutes) 0.0) (flip ?bitten ?bite ?eat)))
