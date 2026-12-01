; ----------------------------------------------------------------------------
; age.mc - the yearly age stamp.
;
; age is a (per feel) attr, felt by its bearer the moment it is written, so he holds
; {@self age <years>} and his own rules read it. age-band and age-span are (per obs)
; (auto-percept) attrs every observer internalizes on sight. Nothing else has to mint anything.
;
; They were written by refresh_all_age_attrs, which was stripped as content in the
; C++ migration and never rewritten - so for as long as that hole stood, no NPC in
; the parish had an age at all, and every rule gating on a band (most of the
; social corpus: courtship, betrothal, affairs, conception, immigration) could
; never match. This file is that function, as content.
;
; It runs on each person's BIRTHDAY, registered with (register-annual-func ..) when they are
; created, and once more at creation so nobody waits a year for their first band.
; ----------------------------------------------------------------------------

; age_bands - the perceptible age ladder, as authored data.
;
; A man reads his own age as a number; of others he holds only the PERCEIVED
; band - {?o age-band <band>} - which role filters test. This table is where the ladder lives; macros/age-macros.mc reads
; the same bands in its threshold predicates and MUST stay in lockstep with it.
;
;   band     - the band kind stamped on the age-band attr; the age it begins at is
;              its kind's (from-age ..). ROWS ASCEND: the walk keeps the LAST row
;              whose age the age has reached, so the order of the rows IS the ladder.
;   span-*   - the +/-1 proximity window written to the age-span attr, which is
;              what the age-peer checks read ("same or adjacent band") without
;              doing arithmetic. The end bands clamp against themselves.
;
; Narrow under 30, wide at 30+: an age-peer is a tight notion among the young and
; a loose one among adults, and that asymmetry is the whole point of the ladder.
(define-table age_bands
  (fields band span-lo span-mid span-hi)
  (record [k infant]       [k infant]       [k infant]       [k juvenile])
  (record [k juvenile]     [k infant]       [k juvenile]     [k adolescent])
  (record [k adolescent]   [k juvenile]     [k adolescent]   [k youth])
  (record [k youth]        [k adolescent]   [k youth]        [k young-adult])
  (record [k young-adult]  [k youth]        [k young-adult]  [k middle-aged])
  (record [k middle-aged]  [k young-adult]  [k middle-aged]  [k mature])
  (record [k mature]       [k middle-aged]  [k mature]       [k elderly])
  (record [k elderly]      [k mature]       [k elderly]      [k elderly]))

(define-func refresh-age (?h)
  (age (attr ?h birth-date)): ?yrs
  (set-attr ?h age ?yrs)
  (bind @nothing ?band)
  (bind @nothing ?span-lo)
  (bind @nothing ?span-mid)
  (bind @nothing ?span-hi)
  ; The rows ascend, so the LAST row the age has reached is the band - no
  ; comparison against an upper bound, and adding a band is a row, not a branch.
  (for-each-row age_bands
      [/band ?b] [/span-lo ?sl] [/span-mid ?sm] [/span-hi ?sh]
    (if (>= ?yrs (from-age ?b))
      (then
        (bind ?b ?band)
        (bind ?sl ?span-lo)
        (bind ?sm ?span-mid)
        (bind ?sh ?span-hi))))
  (if (substantial ?band)
    (then
      (set-attr ?h age-band ?band)
      ; The span is a plural attr, so last year's window has to come off before
      ; this year's goes on. Dropping every band is idempotent and costs eight
      ; removes a year; tracking which three were there would not be cheaper.
      (for-each-row age_bands [/band ?old]
        (remove-attr-item ?h age-span ?old))
      (add-attr-item-unique ?h age-span ?span-lo)
      (add-attr-item-unique ?h age-span ?span-mid)
      (add-attr-item-unique ?h age-span ?span-hi)))
  (age-looks ?h ?yrs))

; ----------------------------------------------------------------------------
; start-aging - stamp a new person's age now and book the yearly re-stamp on
; their birthday. Called by every creation path: the founder pass, the immigrant
; arrival, and a birth.
; ----------------------------------------------------------------------------

(define-func start-aging (?h)
  (refresh-age ?h)
  ; A man first stamped past middle age has thinned through the years before this one.
  (thin-hair ?h (- (attr ?h age) (from-age [k middle-aged]) 1))
  (attr ?h birth-date): ?bd
  (register-annual-func (month ?bd) (day ?bd) refresh-age ?h))

; Each year from middle age a full head may begin to thin, and thinning hair go.
(define-const k-balding-chance-per-year 0.03)

(define-const k-bald-chance-per-year 0.05)

; How much hair a year older: full may begin to thin, thinning may go.
(define-func thinned-hair (?amount)
  (cond (case (and (eq ?amount [k full-head]) (chance k-balding-chance-per-year)) [k balding])
        (case (and (eq ?amount [k balding]) (chance k-bald-chance-per-year)) [k bald])
        (else ?amount)))

; A man's hair after ?years more of thinning; a woman's keeps.
(define-func thin-hair (?h ?years)
  (rng-stream looks)
  (if (eq (attr ?h gender) [k male])
      (then
        (attr ?h hair): ?hair
        (qualities-value ?hair [k hair-amount]): ?was
        (bind ?was ?amount)
        (repeat (max 0 ?years)
          (bind (thinned-hair ?amount) ?amount))
        (if (not (eq ?amount ?was))
            (then (set-attr ?h hair (refine-qualities ?hair (compose-qualities [k head-hair] ?amount))))))))

; Facial hair of ?kind as he grows it: his head hair's colour, trimmed, bushy or waxed.
(define-func grown-facial-hair (?h ?kind)
  (rng-stream features)
  (cond (case (eq ?kind [k clean-shaven]) (compose-qualities ?kind))
        (else (compose-qualities ?kind (qualities-value (attr ?h hair) [k hair-color])
                             (table-sample-weighted facial_hair_style_dist value weight)))))

; At each age stamp: a man's facial hair is chosen when he comes of age, from middle age his hair
; thins a year at a time, and his gait follows his years.
(define-func age-looks (?h ?years)
  (rng-stream looks)
  (if (and (eq (attr ?h gender) [k male])
           (>= ?years (from-age [k young-adult]))
           (unsubstantial (attr ?h facial-hair)))
      (then (set-attr ?h facial-hair (grown-facial-hair ?h (table-sample-weighted facial_hair_dist value weight)))))
  (if (>= ?years (from-age [k middle-aged]))
      (then (thin-hair ?h 1)))
  (derive-gait ?h))
