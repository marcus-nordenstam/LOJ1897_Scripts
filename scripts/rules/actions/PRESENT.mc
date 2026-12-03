; ----------------------------------------------------------------------------
; PRESENT ?recipient ?hand - hold out what ?hand grips to ?recipient. While it runs his body says
; it on ?recipient's public bb: `receive-from` @self and `giving` the thing. Taking it is the
; recipient's own act; the offer places nothing. It stands until its proposer withdraws it, and
; however it ends it clears both.
; ----------------------------------------------------------------------------

(action {@self PRESENT ?recipient ?hand}:?PRESENT
  (belief-timeout 1 min)
  (sided aux left-hand-motor right-hand-motor)
  (tar [k human] @object)
  (construed-act provision-act)
  (duration procedural)
  (presentation
    (preroll 0.0) (in 0.3) (out 0.3))
  (init
    (spatial ?hand grip /env): ?held
    (check (substantial ?held))
    (bb-public-write ?recipient bbk-receive-from @self)
    (bb-public-write ?recipient bbk-giving (head ?held)))
  (cease
    (bb-public-clear ?recipient bbk-receive-from)
    (bb-public-clear ?recipient bbk-giving)))
