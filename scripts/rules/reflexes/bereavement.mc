; ----------------------------------------------------------------------------
; bereavement - a death construes as a bereavement (its value, dead, declares bereavement-act;
; reflexes/construe-acts.mc): a man who learns that one close to him is dead (a close tie: a parent, a
; child, a brother or sister, a spouse or a lover), by seeing the body or by being told, grieves him -
; grief whose focus is the one lost, caused by the death. While the body lies unburied the grief takes
; him to it (drivers/bereaved-driver.mc).
; ----------------------------------------------------------------------------

(define-const k-bereavement-grief-hours 720)

(reflex {?death-value bereavement-act ?dead ?bereavement-act}
  (when (substantial (any {@self (labels-named-under [k close-ties]) ?dead})))
  (effects (mint-emotion-caused [k grief] ?dead k-bereavement-grief-hours ?bereavement-act)))
