; ----------------------------------------------------------------------------
; PRESENT ?recipient ?hand - hold out what ?hand grips to ?recipient. The offer it shows is on its
; exchange's board, written by the give (funcs/exchange.mc); taking it is the man offered's own act.
; It stands until its proposer withdraws it.
; ----------------------------------------------------------------------------

(action {@self PRESENT ?recipient ?hand}:?PRESENT
  (belief-timeout 1 min)
  (sided aux left-hand-motor right-hand-motor)
  (tar [k human] @object)
  (construed-act provision-act)
  (duration procedural)
  (presentation
    (preroll 0.0) (in 0.3) (out 0.3)))
