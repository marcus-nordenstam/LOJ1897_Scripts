; ----------------------------------------------------------------------------
; wounds - how a wound aches and heals. A blow stamps its part's wounded-at (yield-evidence); each
; wound on the part aches at its soreness until its heal-days have passed since, and then it is
; healed: one that scars stays among the part's blemishes, any other leaves them at the next
; midnight. Every soreness is under the pain that rouses a sleeper, so a healing man sleeps the
; night through.
; ----------------------------------------------------------------------------

(define-table wound_healing (fields wound soreness heal-days scars)
  (record [k bruise]         0.04 14 0)
  (record [k ligature-mark]  0.05 10 0)
  (record [k bite-wound]     0.05 14 0)
  (record [k blunt-wound]    0.06 21 0)
  (record [k slash-wound]    0.07 28 1)
  (record [k puncture-wound] 0.08 42 1)
  (record [k burn-wound]     0.08 42 1))

; The soreness ?wound on ?part aches with until its heal-days have passed, else 0.
(define-func wound-soreness (?part ?wound)
  (bind 0.0 ?aching)
  (if (and (table-match wound_healing wound ?wound soreness ?soreness heal-days ?heal-days)
           (< (elapsed /days (attr ?part wounded-at)) ?heal-days))
      (then (bind ?soreness ?aching)))
  ?aching)

; The ache of ?body's unhealed wounds, the largest soreness among them.
(define-func wound-ache (?body)
  (bind 0.0 ?ache)
  (for-each ?part (spatial ?body parts /env)
    (for-each ?wound (attr-values ?part blemishes)
      (bind (max ?ache (wound-soreness ?part ?wound)) ?ache)))
  ?ache)

; True when ?wound on ?part has healed and leaves no scar.
(define-func wound-heals-away (?part ?wound)
  (and (table-match wound_healing wound ?wound heal-days ?heal-days scars ?scars)
       (= ?scars 0)
       (>= (elapsed /days (attr ?part wounded-at)) ?heal-days)))

; A healed wound that leaves no scar leaves its part.
(define-func /nightly heal-wounds ()
  (for-each ?body (env-entities [k human])
    (for-each ?part (spatial ?body parts /env)
      (for-each ?wound (attr-values ?part blemishes)
        (if (wound-heals-away ?part ?wound)
            (then (remove-attr-item ?part blemishes ?wound)))))))
