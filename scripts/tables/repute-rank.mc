; respectability bands -> monotonic rank (worst -> best). The unappraised
; default (-1) is supplied at the call site, so a trust
; post's req-repute gate fails a worker with NO proven band.
(define-table repute-rank
  (fields band rank)
  (record scandalous   0)
  (record disreputable 1)
  (record questionable 2)
  (record respectable  3)
  (record exemplary    4))
