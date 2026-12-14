; ----------------------------------------------------------------------------
; practise - an act @self carried through adds to his practice in the domain its kind practises
; (funcs/skill.mc).
; ----------------------------------------------------------------------------

(reflex {@self (flag-labels track-skill-level) ? /succ}:?practised-act
  (effects (practise (practised-domain ?practised-act))))
