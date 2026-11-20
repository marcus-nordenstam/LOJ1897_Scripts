; ----------------------------------------------------------------------------
; wounds - how a wound aches and heals. A blow stamps its part's wounded-at (yield-evidence); each
; wound on the part aches at its soreness until its heal-days have passed since, and then it is
; healed and leaves the part's blemishes at the next midnight, a scar in its place where it scars.
; Every soreness is under the pain that rouses a sleeper, so a healing man sleeps the night through.
; ----------------------------------------------------------------------------

(define-table wound_healing (fields wound soreness heal-days scars)
  (record [k bruise]         0.04 14 0)
  (record [k ligature-mark]  0.05 10 0)
  (record [k bite-wound]     0.05 14 0)
  (record [k blunt-wound]    0.06 21 0)
  (record [k slash-wound]    0.07 28 1)
  (record [k puncture-wound] 0.08 42 1)
  (record [k burn-wound]     0.08 42 1))

; True when ?wound on ?part has healed: its heal-days have passed since the part was wounded.
(define-func wound-healed (?part ?wound)
  (and (table-match wound_healing wound ?wound heal-days ?heal-days)
       (>= (elapsed /days (attr ?part wounded-at)) ?heal-days)))

; The soreness an unhealed ?wound on ?part aches with, else 0.
(define-func wound-soreness (?part ?wound)
  (bind 0.0 ?aching)
  (if (and (table-match wound_healing wound ?wound soreness ?soreness)
           (not (wound-healed ?part ?wound)))
      (then (bind ?soreness ?aching)))
  ?aching)

; The ache of ?body's unhealed wounds, the largest soreness among them.
(define-func wound-ache (?body)
  (bind 0.0 ?ache)
  (for-each ?part (spatial ?body parts /env)
    (for-each ?wound (attr-values ?part blemishes)
      (bind (max ?ache (wound-soreness ?part ?wound)) ?ache)))
  ?ache)

(define-func wound-scars (?wound)
  (and (table-match wound_healing wound ?wound scars ?scars) (= ?scars 1)))

; A healed wound leaves its part, and a scar where it scars.
(define-func /nightly heal-wounds ()
  (for-each ?body (env-entities [k human])
    (for-each ?part (spatial ?body parts /env)
      (for-each ?wound (attr-values ?part blemishes)
        (if (wound-healed ?part ?wound)
            (then
              (remove-attr-item ?part blemishes ?wound)
              (if (wound-scars ?wound)
                  (then (add-attr-item-unique ?part blemishes [k scar])))))))))
