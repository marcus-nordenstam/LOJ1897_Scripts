; ----------------------------------------------------------------------------
; RUN - WALK at a run. (inherit WALK) IS the body: one travel algorithm, the LOD
; branch at the movement write, the plan in the nav slot. What differs is how it
; looks and how fast it goes - the presentation block - and nothing else. Its
; injected twin (the player's shift-run, no mind, no body) rides the direction steer.
; ----------------------------------------------------------------------------


(action {@self RUN ?dest ?push}:?RUN
  (inherit WALK)
  (flags happening movement running)
  (presentation
    (proc-anim procedural_locomotion)
    (state running)
    (movement-speed k-run-speed-mps)
    (delib-turn-speed k-run-delib-turn-rate)
    (acceleration k-run-accel-mps2)
    (in 0.0) (out 0.0)))

(define-const k-run-speed-mps 5.75)

(define-const k-run-accel-mps2 8.0)
