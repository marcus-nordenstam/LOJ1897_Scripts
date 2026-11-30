; ----------------------------------------------------------------------------
; obligation-hail - a man who turned another's hail down while busy owes him a hail of his own
; (owe-hail-back, funcs/talk.mc, pursued by drivers/hail-obligation-driver.mc). A line he says to
; him in a talk they share, by either man's hail, discharges it.
; ----------------------------------------------------------------------------

(reflex {@self SAY ? ?hailer /succ}
  (when {@self obligation {@self hail ?hailer} ?hailer} (in-same-talk @self ?hailer))
  (effects (end-belief {@self obligation {@self hail ?hailer} ?hailer})))
