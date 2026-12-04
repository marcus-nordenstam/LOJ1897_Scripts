; ----------------------------------------------------------------------------
; The two ends of a pregnancy, as DELIBERATION: deciding to lie with a husband,
; and deciding that the child is due. Neither touches the world - the pregnancy
; is stamped by the HAVE-SEX-WITH action that causes it, and the child is borne
; by the GIVE-BIRTH action. A think only ever proposes.
;
;   marital-coupling-driver - a married, fertile-age woman not already carrying a
;       pregnancy takes her husband to bed. Whether that conception TAKES is not
;       her decision and not this rule's business: HAVE-SEX-WITH rolls it, for a
;       wife and a paramour alike, which is why an affair can produce a child
;       without a second rule anywhere.
;   deliver-driver - she has carried the pregnancy its full term, so the child is due.
;       The father comes off her own {@self pregnant-by ?} belief and rides the task
;       pattern; the give-birth task delivers, names and introduces the child.
;
; The term is measured against pregnant-when, which is her own self-belief (every
; self-attr is mirrored as one) - never an attr read, which would be outside the
; wake plane.
; ----------------------------------------------------------------------------


; Per-month odds that a fertile wife and her husband share a bed at all, and the
; odds that a coupling takes. Their product is the monthly conception rate.
(define-const k-marital-coupling-chance 0.5)

(driver marital-coupling-driver
  (cooldown 1 m try-once)
  (rng-stream births)

  ; A married, fertile-age woman not already carrying a pregnancy. Spelled as
  ; SEPARATE role filters, not as the fertile_wife macro: that macro expands to one
  ; (and ..), and a single op filter never joins the alpha - the role would carry no
  ; membership at all and the rule would never be admitted.
  (belief {@self isa [k human], condition [k alive]}
              {@self gender [k female]}
              {@self age-band [k youth|young-adult|middle-aged]}
              {@self spouse ?}
              -{@self pregnant-by ?}

    ; her husband, and under the same roof - a coupling needs both bodies present.
    (role ?husband {@self spouse ?husband}
                   (spatial ?husband co-located-building @self)

      (when (latch-eval (chance k-marital-coupling-chance)))

      (declare-utility want)

      (effects
        (maintain-proposal {@self HAVE-SEX-WITH ?husband})))))

; The child is due. A woman at term bears it ahead of any errand - labour is not
; something she chooses to postpone - but below the survival aspects.
(driver deliver-driver
  (cooldown 1 d try-until-succ)

  (belief {@self pregnant-by ?}
              {@self pregnant-when ?conceived-when}
    (role ?father {@self pregnant-by ?father}

      (when (>= (elapsed /weeks ?conceived-when) k-gestation-weeks))

      (declare-utility crisis)

      ; Begun, not maintained: the delivery ends the pregnancy this gate reads, and a birth begun
      ; is seen through - the child named and introduced.
      (lint-waive begin-proposal)
      (effects
        (begin-proposal {@self give-birth ?father})))))

; Whole weeks of gestation before a pregnancy delivers - the span the deliver rung
; measures against pregnant-when.
(define-const k-gestation-weeks 39)
