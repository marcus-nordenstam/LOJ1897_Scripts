; ----------------------------------------------------------------------------
; SUPER-RUN - WALK at a sprint, and the player's alone. Nothing proposes it: it exists
; so a developer can cross the town on foot to look at something, and it is injected on
; the player's legs the way WALK and RUN are (CTRL+W).
;
; (inherit WALK) IS the body - one travel algorithm, the LOD branch at the movement
; write, the plan in the nav slot. The presentation is the run's, because a walk cycle
; played at this speed reads as a man being dragged, and the speed is the point.
; ----------------------------------------------------------------------------


(action {@self SUPER-RUN ?dest ?push}:?SUPER-RUN
  (inherit WALK)
  (flags happening movement sprinting)
  (presentation
    (proc-anim procedural_locomotion)
    (state running)
    (movement-speed k-super-run-speed-mps)
    (delib-turn-speed k-run-delib-turn-rate)
    (acceleration k-super-run-accel-mps2)
    (in 0.0) (out 0.0)))

; SUPER-RUN is the player debug sprint - five times a run, and nothing an NPC
; proposes. The turn rate stays the run's: a man who cannot steer at speed is
; no use for crossing the town to look at something.
(define-const k-super-run-speed-mps 28.75)

(define-const k-super-run-accel-mps2 40.0)
