; respectability bands -> monotonic rank (worst -> best). The unappraised
; default (-1) is supplied at the call site, so a trust
; post's req-repute gate fails a worker with NO proven band.
(define-table repute_rank
  (fields band rank)
  (record [k scandalous]   0)
  (record [k disreputable] 1)
  (record [k questionable] 2)
  (record [k respectable]  3)
  (record [k exemplary]    4))
