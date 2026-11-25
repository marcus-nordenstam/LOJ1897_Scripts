; Once a day a man with a job books the alarms that wake him to set out for its shifts: an onset
; on a clock read through a func waits for a think, and a man with nothing going on has none.
(think shift-alarms
  (cooldown 1 d try-once)
  (cease-after-fire)
  (role ?job {@self job ?job}
    (effects (book-shift-alarms ?job))))
