; ----------------------------------------------------------------------------
; construe-speech (reflex) - a line is construed as its class says, and as the questioning or the
; telling it is of the man it is said to.
;
; A SAY carries its line in the target and its addressee in the aux, and the line's class
; is a qualifier of its msg, (formulaic /insult ..). Each (construed-act ..) tag of the class
; (ontology/concepts.mon) construes the SAY as that act of the speaker's against the
; addressee, so an insult is taken as a slight. Runs in every holder's mind, the speaker's
; own included; an unclassified line construes nothing of its class. A line said to @self by
; another is a questioning-act or a telling-act of the speaker's toward him (reflexes/hearing-reflex.mc).
; Every line he says or is said stirs what he feels about what it names (stir-line).
; ----------------------------------------------------------------------------

(reflex {?speaker SAY ?msg ?audience /ever}:?SAY
  (lint-waive reflex-duplicate-pattern)
  (msg-construal ?msg):?class
  (when (substantial ?class))
  (effects
    (for-each ?construal (construals-of ?class)
      (construe ?SAY ?construal ?speaker ?audience))))

(reflex {?teller SAY ?told ?told-to /ever}:?telling
  (lint-waive reflex-duplicate-pattern)
  (when (and (neq ?teller @self) (said-to-me ?told-to)))
  (effects (construe ?telling (flip (matches ?told (qs ?..)) questioning-act telling-act) ?teller @self)))

(reflex {?sayer SAY ?line ?hearer /ever}
  (lint-waive reflex-duplicate-pattern)
  (when (or (eq ?sayer @self) (said-to-me ?hearer)))
  (effects (stir-line ?line (eq ?sayer @self))))
