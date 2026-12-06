; ----------------------------------------------------------------------------
; consummate (action) - the durative intimate act of an affair. The
; think half (drivers/affair-consummate-driver.mc) decides - whenever two lovers
; are co-present and it is discreet enough - and PROMOTES this act; here the act
; RUNS for its duration, which is what holds both lovers co-present long enough
; for the tryst to land (and long enough for a prying servant to catch them).
;
; The begun-then-ended {@self HAVE-SEX-WITH ?paramour} act-belief IS the record on
; the actor's side (the engine ends it here at completion, stamping the interval);
; this body writes the reciprocal record on the paramour and advances the mutual
; attraction. HAVE-SEX-WITH carries the (flags abduct) decoration, so committing it lets
; a co-present witness abduce the {cheater lover paramour} bond.
; ----------------------------------------------------------------------------


; ~45 minutes: a real dwell, not an instant. Both lovers run their own copy
; (each sees the other as a co-present lover), so both are held for the window.
(action {@self HAVE-SEX-WITH ?paramour}:?HAVE-SEX-WITH
  (construed-act sensual-act)
  (motor body-motor)
  (presentation
    (preroll 0.0) (in 0.5) (out 0.5))
  (duration (seconds 45 min))
  ; All its isim handler did: validate the partner and let the dispatcher roll the act
  ; back. Conception was always the corpus's, and it is below.
  (effects
    ; CONCEPTION. The one place a pregnancy begins, so a wife and a paramour
    ; conceive by the same physics and an affair can produce a child without a
    ; rule of its own. A man, or a woman past her years or already carrying,
    ; falls straight through: pregnant-when is what the gestation clock is read
    ; against, so it is only ever stamped on someone who can carry.
    (attr @self age): ?her-age
    (tolerate (and (= (attr @self gender) [k female])
         (>= ?her-age k-fertile-age-min)
         (<= ?her-age k-fertile-age-max)
         (unsubstantial (attr @self pregnant-when))
         (chance k-conception-chance))): ?conceived
    (if ?conceived
      (then
        (set-attr @self pregnant-when (time date))
        (set-attr @self pregnant-by ?paramour)))
    ; The reciprocal act-record on the paramour (the actor's own side is the
    ; begun-then-ended running act-belief, auto-ended at completion).
    (begin-belief {?paramour HAVE-SEX-WITH @self /momentary})
    ; The tryst advances the affair on both sides.
    (feel-stance ?paramour [k attraction] 0.5)
    ; TELEPATHY - a rule cannot move ANOTHER mind's stance. Restore this as the other
    ; party's own reflex on the act. Commented out pending that redesign.
    ; (feel-stance ?paramour @self attraction 0.5)
    (set-outcome ?HAVE-SEX-WITH /succ)))

; Odds that one coupling takes, and the years over which a woman can carry.
; Rolled by HAVE-SEX-WITH, so a marriage and an affair conceive alike.
(define-const k-conception-chance 0.1)

(define-const k-fertile-age-min 16)

(define-const k-fertile-age-max 49)
