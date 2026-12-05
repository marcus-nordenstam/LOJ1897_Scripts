; How far a look carries (identity plan R20): the true distance is divided by the beholder's eyesight
; times what the light where the man seen stands leaves of a look, times what the weather leaves of it
; when either of them is outdoors. It bears on a man noticeable about a crime alone: anyone else in view
; within 30 m is known in any light. A level or strength no row names leaves all of it.
(define-table light_sight (fields level factor)
  (record [k lit] 1.0)
  (record [k dim] 0.5)
  (record [k unlit] 0.15))

; The weather attr a region holds, its strength, and what that leaves of a look outdoors.
(define-table weather_sight (fields attr strength factor)
  (record fog [k light] 0.7)
  (record fog [k medium-strength] 0.4)
  (record fog [k heavy] 0.2)
  (record rain [k light] 0.95)
  (record rain [k medium-strength] 0.85)
  (record rain [k heavy] 0.7)
  (record snow [k light] 0.95)
  (record snow [k medium-strength] 0.85)
  (record snow [k heavy] 0.7))
