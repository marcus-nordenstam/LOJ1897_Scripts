; ----------------------------------------------------------------------------
; familiarity - a face is familiar once seen on k-familiar-days distinct days
; (Merlin docs/knowledge_and_terms.md 4.3): two lodgers under one roof see each other every day, so by the third each holds the other
; a familiar face; being told of a man never raises it. Seeds state only; nothing here proposes; the
; validate func reads. The funcs are written once here and included by familiarity-jump.mc.
; ----------------------------------------------------------------------------

(include "talk/talk.mc")

(define-func familiarity-startup ()
  (seed-property)
  (spatial (head (env-entities pub-building)) space /env): ?town
  (movement-nth-home ?town 0): ?lodging
  (setup-cast lodger-a (make-human ?lodging lower male))
  (setup-cast lodger-b (make-human ?lodging lower male))
  (initialize-minds)
  (talk-household ?lodging))

; (familiarity-familiar ?who ?other) - ?who, in his own mind, holds ?other's face familiar.
(define-func familiarity-familiar (?who ?other)
  (enter-mind ?who)
  (bind ?fam-other (debug-to-mind ?other))
  (if (is-object ?fam-other) (then (familiar ?fam-other)) (else @false)): ?fam-familiar
  (exit-mind)
  ?fam-familiar)

(define-func familiarity-validate ()
  (expect (familiarity-familiar (setup-cast lodger-a) (setup-cast lodger-b))
          "familiarity: a lodger seen every day is no familiar face")
  (expect (familiarity-familiar (setup-cast lodger-b) (setup-cast lodger-a))
          "familiarity: a lodger seen every day is no familiar face"))

; Nothing is inhibited: the lodgers live the week as the town does.
(define-setup familiarity
  level "Theatres/demo_tech_level_v2.gr-scene"
  start "1700-01-01"
  make familiarity-startup)
