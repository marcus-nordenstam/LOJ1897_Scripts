; How far a look carries (identity plan R20): the true distance is divided by the beholder's eyesight
; times what the light where the man seen stands leaves of a look, times what the weather leaves of it
; when either of them is outdoors. It bears on a man noticeable about a crime alone: anyone else in view
; within 30 m is known in any light. A level or strength no row names leaves all of it.
(define-table light-sight (fields level factor)
  (record lit 1.0)
  (record dim 0.5)
  (record unlit 0.15))

; The weather attr a region holds, its strength, and what that leaves of a look outdoors.
(define-table weather-sight (fields attr strength factor)
  (record fog light 0.7)
  (record fog medium-strength 0.4)
  (record fog heavy 0.2)
  (record rain light 0.95)
  (record rain medium-strength 0.85)
  (record rain heavy 0.7)
  (record snow light 0.95)
  (record snow medium-strength 0.85)
  (record snow heavy 0.7))
