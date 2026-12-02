; ----------------------------------------------------------------------------
; SIT ?seat - @self sits on ?seat from the spot he stands on within its footprint ((find-spot @self
; [/seat_of ?seat])): he turns to face the way it faces and the sitting animation seats him; his box is
; his box, sitting or standing. It holds his legs while he sits: presented until what proposed it lets
; it go, unpresented an hour at a time.
; ----------------------------------------------------------------------------

(action {@self SIT ?seat}:?SIT
  (within-reach)
  (belief-timeout 1 h)
  (construed-act rest-act)
  (motor legs-motor)
  (tar @excl [k seat] @object)
  (duration
    (cond (case (and (real-clock) (presented-lod)) procedural)
          (else (seconds 60 min))))
  (presentation
    (anim Motion_Uni_Sitting_Talking_01)
    (anim-flags loop reset)
    (state sitting)
    (preroll 0.0) (in 0.4) (out 0.4))
  (init
    (check (spatial @self can-reach ?seat /env))
    (face-as @self ?seat)))
