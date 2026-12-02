; ----------------------------------------------------------------------------
; age-consts.mc - the ages the age rules read.
;
; The ladder (concepts.mon `age-band`, each band's (from-age ..) the source of truth):
;   infant 0-2 < child 3-9 < adolescent 10-15 < youth 16-17 < young-adult 18-29
;   < middle-aged 30-49 < mature 50-69 < elderly 70+
; ----------------------------------------------------------------------------




; AGE-PEER CHECK (inlined by each caller). "Are @self and
; ?other in the SAME or an ADJACENT band?" = is @self's age-band within ?other's
; perceived age-span (its band +/- 1). The ladder is narrow when young and wide when
; old, so that is ~a few years among children and ~a generation among adults.
;
; This CANNOT be one (believes ...) call. age-span is a PLURAL belief, and an
; inline (any {@self age-band}).target in its target slot does NOT resolve against it (it
; matches only SINGLE @excl beliefs, e.g. gender / class-situation). The band must be
; a BOUND variable, and the bind must live in the @self role (evaluated once for the
; deliberating self) - binding in the ?other role re-binds per candidate. Each caller
; uses:
;   (belief  ... (believes {@self  age-band ?peer_band}))
;   (role ?other ... (believes {?other age-span ?peer_band}))

; The age a child is first his own master: younger, he stays where he is (small-child-driver).
(define-const k-small-child-years 6)
