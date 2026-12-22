; ----------------------------------------------------------------------------
; obligation-worship - attending a church service discharges the Sunday obligation.
; ----------------------------------------------------------------------------

(reflex {@self attend-church-service /succ}
  (effects
    (for-each ?obligation (every <obliged-to-worship @self ?>:@o)
      (end-belief ?obligation))))
