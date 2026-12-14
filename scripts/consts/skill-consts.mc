; ----------------------------------------------------------------------------
; skill-consts.mc - how practice becomes skill (funcs/skill.mc).
; ----------------------------------------------------------------------------

; What one act carried through adds to a man's practice in its domain, and what of his practice
; survives a day he leaves it be.
(define-const k-skill-gain-per-run 1.0)
(define-const k-skill-retention-per-day 0.995)

; The skill-level rungs, weakest first: the first needs k-skill-first-rung-accum of practice, each
; above it k-skill-rung-accum-ratio times the one below; a rung is entered at (1 +
; k-skill-rung-hysteresis) of its mark and held down to (1 - k-skill-rung-hysteresis) of it.
(define-const k-skill-rungs [[k beginner] [k competent] [k proficient] [k virtuoso]])
(define-const k-skill-first-rung-accum 2.0)
(define-const k-skill-rung-accum-ratio 4.0)
(define-const k-skill-rung-hysteresis 0.04)
