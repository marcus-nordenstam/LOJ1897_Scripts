; DORMANT - this lane never ran; revived on the doc-table deeds / articles with its own gauntlet.
;; ----------------------------------------------------------------------------
;; close_business - the per-owner business-FAILURE decision.
;;
;; The flat annual 2% market cull becomes per-proprietor pressure: each December a
;; business owner weighs his OWN standing (means + merit) against the town's
;; economic weather and may resolve to wind the firm up. A struggling man (low
;; wealth, slack diligence) in a downturn or panic folds far more readily than a
;; wealthy, diligent one in an expansion - so failures cluster on the weak in bad
;; years, instead of striking uniformly at random.
;;
;; ACTOR = the proprietor, identified from his OWN beliefs, NO world scan. ?org is
;; a produced-restricted role threaded off ?job ({@self job ?job}):
;;   {?job org [k business]:?org} - he is seated at ?org AND ?org is-a
;;                            trading firm, so churches / clubs / hospitals (public
;;                            orgs, never "fail" this way) are excluded. The
;;                            kind-cast matches the org OBJECT's permanent kind -
;;                            never the decaying {?org isa ...} belief, which
;;                            lapses at ~9 months and would darken the gate for
;;                            any firm older than that. AND
;;   {?org founder @self}   - the OWNER test. `founder`'s target is the REAL founder,
;;                            so this holds ONLY for him. (record alone is NOT
;;                            owner-exclusive: orient_errand mints {?org record ?art}
;;                            for ANY worker who reads the articles at church - so a
;;                            mere employee would falsely pass a record-only gate.)
;; The articles read (any {?org record ?art}) stays in (when ...) - a
;; role filter cannot bind, and the suffix bind provably threads to the lifecycle
;; block (same eval env; the retire / sack routing thinks rely on it).
;;
;; TIMING: a yearly timer ((cooldown 1 y)) runs the failure roll once a year and
;; mints the LATCHED winding-up goal. The derived means / merit dims are (target ...)
;; reads, cached annually by derive_prototypes - the same reads the founding rules use.
;;
;; The routing (go / dwell) and the winding-up ACT live in the mirror errand file
;; npc-act/close_business_errand.mc.
;; ----------------------------------------------------------------------------


;; --- the decision -------------------------------------------------------------
;(think close_business
;  ; ANNUAL: a yearly timer runs the failure roll once per year.
;  (cooldown 1 y try-once)
;  (rng-stream business)

;  ; Light @self gate; the owner + business-kind identification is the cached
;  ; ?org role; the articles filter caches as EXISTENCE and binds ?art at fire.
;  (belief {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
;    (role ?job {@self job ?job}
;      (role ?org {?job org [k business]:?org}    ; produced-restricted: ?org threaded off ?job
;                 {@self wealth ?wealth}
;                 {?org founder @self}
;                 {?org record ?art}

;        ; The once-a-year failure roll (base x climate x means-penalty x merit-penalty;
;        ; wealth / diligence are his OWN derived dims, read as the founding rules do), an
;        ; ONSET: (latch-eval) rolls it at the fire and LOCKS it once the goal holds (it
;        ; re-rolls each year until it lands). MAINTENANCE - the decision OWNS the winding-up
;        ; goal focused on his OWN articles end to end. The ?org role's {?job org [k org
;        ; business]:?org} filter is the CONTINUOUS completion gate: while he is still the seated
;        ; proprietor the goal stands; once close_business_act shutters the premises and
;        ; reconcile-closed (perceiving the closed doors) ends his {@self job ?job}, the
;        ; ?job role drops (and ?org with it) and the when-unsupported-effects retract the goal.
;        (when (latch-eval
;                (chance (* (* (business_failure_base) (business_failure_climate_mult))
;                           (* (+ 1.0 (* (business_failure_means_weight) (- 1.0 ?wealth)))
;                              (+ 1.0 (* (business_failure_merit_weight)  (- 1.0 (diligence)))))))))
;        (declare-utility errand)
;        (effects       (begin-goal {@self CLOSE-BUSINESS ?art}))
;        (when-unsupported-effects (set-outcome {@self goal {@self CLOSE-BUSINESS ?art}} /succ))))))
