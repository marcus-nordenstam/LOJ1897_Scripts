; ----------------------------------------------------------------------------
; AWAIT ?target - stand facing ?target, waiting on him. It holds the legs until its proposer
; withdraws it: unpresented he turns to face ?target at the start, presented he keeps
; turning to face him as he moves.
; ----------------------------------------------------------------------------

(action {@self AWAIT ?target}:?AWAIT
  (flags pingpong-anim reset-anim randomize-start-anim)
  (belief-timeout 1 h)
  (motor legs-motor)
  (tar [k human] @object)
  (duration procedural)
  (presentation
    (anim-male "male-idle")
    (anim-female "female-idle")
    (preroll 0.0) (in 0.2) (out 0.2))
  (init
    (if (unpresented-lod)
        (then (face-toward @self ?target))))
  (effects
    (if (presented-lod)
        (then (steer-facing @self ?target)))))
