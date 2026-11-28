; DORMANT - this lane never ran; revived on the doc-table deeds / articles with its own gauntlet.
;; ----------------------------------------------------------------------------
;; LIST-FOR-SALE ?building - put a building @self owns up for sale: its deed goes on every
;; for-sale listing, and he knows it is on the market. Whether to sell is the proposer's.
;; ----------------------------------------------------------------------------

;(action {@self LIST-FOR-SALE ?building}:?LIST-FOR-SALE
;  (tar [k building] @object)
;  (motor body-motor)
;  (duration (seconds 30 min))
;  (effects
;    (list-for-sale ?building)
;    (begin-belief {?building availability [k for-sale]})
;    (set-outcome ?LIST-FOR-SALE /succ)))
