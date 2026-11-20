; ----------------------------------------------------------------------------
; RUN - WALK at a run. (inherit WALK) IS the body: one travel algorithm, the LOD
; branch at the movement write, the plan in the nav slot. What differs is how it
; looks and how fast it goes - the presentation block - and nothing else. Its
; injected twin (the player's shift-run, no mind, no body) rides the direction steer.
; ----------------------------------------------------------------------------

(include "../../macros/tunables.mc")

(action {@self RUN ?dest}:?RUN
  (salient)
  (inherit WALK)
  (presentation
    (proc-anim procedural_locomotion)
    (state running)
    (movement-speed (run_speed_mps))
    (delib-turn-speed (run_delib_turn_rate))
    (acceleration (run_accel_mps2))
    (in 0.0) (out 0.0)))
