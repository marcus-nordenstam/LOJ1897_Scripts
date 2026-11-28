; ----------------------------------------------------------------------------
; closure_macros.mc - the no-telepathy business-teardown primitives.
;
; A closing owner NEVER writes a worker's mind. Instead he sets a PERCEIVABLE
; physical fact on the workplace BUILDING - the doors are shuttered - and workers
; reconcile their own stale employment beliefs when they turn up and find it shut
; (rules/thinks/reconcile-closed.mc). This is the primary no-telepathy
; coordination channel (perception at co-presence), not a mind edit.
;
; (shutter-building ?wp): shutter the premises ?wp by writing its struct-status = [k closed]
; (a perceivable physical fact on the BUILDING, ontology/attrs.mon) and locking every door that
; leads out of it, so no walk enters a closed building at either LOD. Since NPCs always front-
; park a building on arrival, a worker RE-OBSERVES it every commute and INTERNALIZES
; {?wp struct-status [k closed]} fresh, and reconcile-closed drops his own stale employment
; beliefs off that PERCEIVED belief - no mind but his own is written. MARK, not destroy:
; the building stays in the world so workers can perceive the state. Content-free and
; general - any closure act (business_failure, dissolution) calls it on the premises.
; ----------------------------------------------------------------------------

; DORMANT - this lane never ran; revived on the doc-table deeds / articles with its own gauntlet.
;(define-func shutter-building (?wp)
;  (set-attr ?wp struct-status [k closed])
;  (for-each ?door (spatial ?wp exits [k door] /env)
;    (set-attr ?door lock-status [k locked])))
