; ----------------------------------------------------------------------------
; Skill: a man gets better at what he does. Every act whose kind declares (track-skill-level
; <domain>) and that he carries through adds to his practice in that domain; practice ebbs day by
; day while he leaves it be; and the rung his practice clears is the skill he holds,
; {@self skill-level <domain> <rung>}. Each rung needs k-skill-rung-accum-ratio times the practice of
; the one below it, entered a little above that and held down to a little below it. His practice
; per domain is a record on his own board (bbk-practice): the practice, when it was last ebbed, and
; the rung it cleared.
; ----------------------------------------------------------------------------

; (practise ?domain) - one more act carried through in ?domain.
(define-func practise (?domain)
  (keep-practice ?domain (+ (ebbed-practice ?domain) k-skill-gain-per-run)))

; (ebbed-practice ?domain) - @self's practice in ?domain, ebbed to now; 0 for none.
(define-func ebbed-practice (?domain)
  (bind (bb-read-rec @self bbk-practice ?domain /accum) ?accum)
  (cond (case (unsubstantial ?accum) 0.0)
        (else (* ?accum
                 (pow k-skill-retention-per-day
                      (/ /float (elapsed /seconds /float (bb-read-rec @self bbk-practice ?domain /at))
                         (seconds 1 d)))))))

; (keep-practice ?domain ?accum) - ?accum is @self's practice in ?domain from now, and he holds the
; rung it clears: a crossing ends the rung he held and begins the new one.
(define-func keep-practice (?domain ?accum)
  (bind (bb-read-rec @self bbk-practice ?domain /rung) ?held)
  (bind (skill-rung ?accum ?held (- (count k-skill-rungs) 1)) ?rung)
  (bb-write-rec @self bbk-practice ?domain /(accum ?accum) /(at (time seconds)) /(rung ?rung))
  (if (neq ?rung ?held)
      (then (if (substantial ?held)
                (then (end-belief {@self skill-level ?domain ?held} /(salience unforgettable))))
            (if (substantial ?rung)
                (then (begin-belief {@self skill-level ?domain ?rung} /(salience unforgettable)))))))

; (skill-rung ?accum ?held ?index) - the strongest rung from ?index down that practice ?accum clears,
; @nothing below the first, @self holding the rung ?held.
(define-func skill-rung (?accum ?held ?index)
  (cond (case (< ?index 0) @nothing)
        (case (>= ?accum (skill-rung-min ?index ?held)) (nth ?index k-skill-rungs))
        (else (skill-rung ?accum ?held (- ?index 1)))))

; (skill-rung-min ?index ?held) - the practice the rung at ?index needs: entered at a little above its
; mark, held down to a little below it.
(define-func skill-rung-min (?index ?held)
  (* k-skill-first-rung-accum
     (pow k-skill-rung-accum-ratio ?index)
     (cond (case (<= ?index (skill-rung-index ?held (- (count k-skill-rungs) 1)))
                 (- 1.0 k-skill-rung-hysteresis))
           (else (+ 1.0 k-skill-rung-hysteresis)))))

; (skill-rung-index ?rung ?index) - where ?rung stands on the ladder, searched from ?index down; -1 for
; none.
(define-func skill-rung-index (?rung ?index)
  (cond (case (< ?index 0) -1)
        (case (eq ?rung (nth ?index k-skill-rungs)) ?index)
        (else (skill-rung-index ?rung (- ?index 1)))))

; ebb-practice (define-func /sleep) - every domain @self has practised ebbs to the night, and a rung
; his practice no longer clears is lost.
(define-func /sleep ebb-practice ()
  (for-each ?domain (bb-read-keys @self bbk-practice)
    (keep-practice ?domain (ebbed-practice ?domain))))
