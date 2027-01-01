; ----------------------------------------------------------------------------
; recency.mc - how many days ago @self last did something, read off the act memories a description
; of the episode finds: (days-since-last <{@self go-drink /succ /ever}>:@o).
; ----------------------------------------------------------------------------

; (last-of ?what) - the most recent episode ?what describes, @nothing when there is none.
(define-func (last-of ?what)
  (flip (none ?what) @nothing (highest /end ?what)))

; (days-since ?episode) - the days since the episode ?episode, 36500 (a hundred years) for anything else: what a
; (when ..) asks of an episode bound before it, (bind ?episode (last-of <..>)).
(define-func (days-since ?episode)
  (flip (is-belief ?episode) (elapsed /days ?episode) 36500))

; (days-since-float ?episode) - the same count as a float, for a caller that weighs it.
(define-func (days-since-float ?episode)
  (flip (is-belief ?episode) (elapsed /days /float ?episode) 36500.0))

; (days-since-last ?what) - the days since the most recent episode ?what describes, 36500 (a hundred
; years) when there is none. The (none ..) gate answers "never done" FIRST, so the recall only runs
; when a record exists. The record is handed to (elapsed ..) whole rather than projected: an /ever
; description matches a RUNNING act as readily as a concluded one, and an ongoing record's .end is
; @ongoing; time-since takes the start of an ongoing event and the end of a concluded one.
(define-func (days-since-last ?what)
  (flip (none ?what) 36500 (elapsed /days (highest /end ?what))))

; (days-since-last-float ?what) - the same count as a float, for a caller that weighs it.
(define-func (days-since-last-float ?what)
  (flip (none ?what) 36500.0 (elapsed /days /float (highest /end ?what))))
