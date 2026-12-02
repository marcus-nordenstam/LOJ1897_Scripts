; ----------------------------------------------------------------------------
; UNGRASP ?spot ?hand - open ?hand over ?spot: whatever it grips comes to rest on ?spot. The
; proposer claimed the spot and reached the hand to it; the spot, not where the hand ended up,
; is where the thing lands, so a reach that falls a little short still sets it down true.
;
; PRESENTED ONLY: unpresented takes PUT's shortcut. Both release through release-grip.
; ----------------------------------------------------------------------------

(action {@self UNGRASP ?spot ?hand}:?UNGRASP
  (within-reach)
  (lod presented)
  (sided aux left-hand-motor right-hand-motor)
  (tar @excl)
  (duration 0)
  (presentation
    (preroll 0.0) (in 0.05) (out 0.05))

  (init
    (check (spatial @self can-reach ?spot /env)))

  (effects
    (spatial ?hand grip /env): ?held
    (check (substantial ?held))
    (for-each ?item ?held
      (release-grip ?item ?spot)
      (detach-entity ?item)
      ; Grym's transform as well as Merlin's bounds: after the detach the scene transform still
      ; carries the hand's pose, and the next feedback pass would put the thing back there.
      (place-entity ?item ?spot))
    (set-outcome ?UNGRASP /succ)))
