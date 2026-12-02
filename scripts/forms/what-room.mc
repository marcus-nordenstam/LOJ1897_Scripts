; The room of kind ?kind ([k bedroom]) within the place ?place stands for: <what-room <what-home ?who> [k
; kitchen]> is the kitchen in his house, as the mind's spatial memory holds its rooms.
(define-form <what-room ?place ?kind>
  <?kind (where (spatial ?place room @o))>)
