; ----------------------------------------------------------------------------
; want-work - a jobless man of working age who needs a wage (job-seeker, below)
; intends to get a job, caused by the life-aim he holds. The intent stands until he is taken
; on: pursue-get-job (drivers/job-search-driver.mc) reads the board, applies and takes up
; an offer.
; ----------------------------------------------------------------------------

(intender want-work
  (answer half-hourly)
  (aspect labour)
  (belief ?aim {@self age ?age}
              {@self life-aim ?}:?aim
              -{@self job ?}
    (belief (job-seeker @self ?age))
    (declare-utility errand)
    (effects (maintain-intent {@self intent {@self get-job}} /(caused-by ?aim)))))

; Labour market: the wealth ceiling above which an NPC does NOT seek waged work (the
; independently wealthy). Wealth is the {@self wealth ?w} belief (~0..1.25, balance/120);
; only the genuinely rich clear this bar. A seeker with no wealth belief yet is treated
; as needing work (the gate defaults them in).
(define-const k-seek-job-wealth-ceiling 1.0)

; (job-seeker ?w ?age): the WORKER-side eligibility to hunt for waged work - working age,
; not disgraced, and not rich enough to live without a wage unless his life-aim is wealth. The wealth leg reads as
; "needs work" for a seeker with no wealth belief yet (the inner (and ..) is false).
; Shared by the two job_search pre-commit cases (head to a known board / search for one).
(define-func job-seeker (?w ?age)
  (any /most-substantial {?w repute ?repute=@nothing})
  (and (>= ?age 16)
       (<= ?age 55)
       (!= ?repute scandalous)
       (or (any {?w life-aim wealth-aim})
           (not (and (any /most-substantial {?w wealth ?wl}) (>= ?wl k-seek-job-wealth-ceiling))))))
