; ----------------------------------------------------------------------------
; hailed-in-vain (reflex) - a man @self hailed in vain goes unhailed for a question for
; k-hailed-in-vain-days (hailed-in-vain, funcs/talk.mc).
; ----------------------------------------------------------------------------

(reflex {@self hail ?who /fail}:?hail
  (on ended)
  (effects (bb-maintain ?who bbk-hailed-in-vain ?hail (seconds k-hailed-in-vain-days d))))
