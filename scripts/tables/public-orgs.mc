; ----------------------------------------------------------------------------
; public_orgs.mc - the public orgs the town NEEDS, as authored config.
;
; A (define-table ...): implementation config with an inline schema, keyed by the
; plain name `public_orgs`. NOT a world entity and NOT an ontology kind - no NPC
; perceives it; it just tells the founding rule what is foundable. (Contrast
; (define-document ...), for an actual in-world document.) The `kind` field holds
; REAL org kinds (the org founded is a real entity); `class-floor` is the
; founder's minimum class.
;
; Read by world-gen: charter-org files each one's charter, and seat-founding-heads
; seats a founder of the right class at its head.
; ----------------------------------------------------------------------------

; head-pos is the founder's job as a SCOPED job kind ([k job <role>]): the founding
; macro mints the head's job mental object + roster entry + work-hours from it
; directly. employee-role stays a bare atom (staff-org -> hire resolves it).
; head-pos MUST be a HEAD kind (is-a head-of-non-household-org) - the one-org
; founding cap and the duty argmax read head-ness off the job kind (the civic
; facilities seat a superintendent). ONE deliberate exception: the university's
; head is duty-assigned among its professors (professor stays a STAFF kind).
(define-table public_orgs
  (fields kind era-min head-pos employee-count employee-role class-floor)
  (record church-org           1700 priest         2 clerk    middle)
  (record hospital-org         1700 physician      6 nurse    upper)
  (record state-school     1700 principal      4 teacher  middle)
  (record university       1700 professor      2 professor upper)
  (record land-registry    1700 superintendent 2 clerk    lower)
  (record company-registry 1700 superintendent 2 clerk    lower)
  (record house-agency     1700 superintendent 2 clerk    lower)
  (record library-org          1700 librarian      1 clerk    middle)
  (record museum-org           1700 curator        1 clerk    middle)
  (record theatre-org          1700 superintendent 1 clerk    lower)
  (record meeting-hall-org     1700 superintendent 1 clerk    lower)
  (record sports-ground-org    1700 superintendent 1 gardener lower))
