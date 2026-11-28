; DORMANT - this lane never ran; revived on the doc-table deeds / articles with its own gauntlet.
;; ----------------------------------------------------------------------------
;; buy-home ?dwell - the BUYER's purchase task (the demand side promotes it from
;; the {@self acquire} desire once choose_home has picked a dwelling; see
;; buy_home_think.mc). Buying a home is a COMPLEX task: it ORCHESTRATES the sale and
;; carries the buyer's own thinking (the ownership + residence beliefs he takes on),
;; delegating the single authoritative ENV record-change to the simple RECORD-SALE
;; action. @self NEVER touches the seller's mind - the deed the act re-points is the
;; public record every future reader sees (most for-sale supply is dead / emigrated
;; owners who hold no mind at all).
;;
;;   settle   : still for sale (per the listing @self READ) and not yet recorded ->
;;              propose the RECORD-SALE act.
;;   take_up  : the record transferred -> mint @self's {own} + {home} (@excl, leaves
;;              the natal home) + {occupant}, drop the read-in for-sale belief, conclude.
;;   lost     : a rival closed first (no longer for sale, never settled) -> abandon.
;; ----------------------------------------------------------------------------

;(task {@self buy-home ?dwell}:?buy-home
;  (tar @excl [k building] @object)
;  (and
;    (try
;      (when (and {?dwell availability [k for-sale]}
;                 -{@self RECORD-SALE ?dwell /succ}))
;      (declare-utility errand)
;      (effects
;               (maintain-proposal {@self RECORD-SALE ?dwell})))
;    (try
;      (when {@self RECORD-SALE ?dwell /succ})
;      (effects
;        (begin-belief {@self own ?dwell})
;        (begin-belief {@self home ?dwell})
;        (begin-belief {?dwell occupant @self})
;        (end-belief {?dwell availability [k for-sale]})
;        (set-outcome ?buy-home /succ)))
;    (try
;      (when (and -{?dwell availability [k for-sale]}
;                 -{@self RECORD-SALE ?dwell /succ}))
;      (effects (set-outcome ?buy-home /fail)))))
