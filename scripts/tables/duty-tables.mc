; ----------------------------------------------------------------------------
; duty_tables.mc - the duty model's authored data.
;
; org_duties: which duties an org KIND requires held. duty-review (duties_think.mc)
; walks these rows and applies every row whose kind the org is-a - so the base
; [k org] rows cover every org, and specific rows add per-kind duties on top.
; Behaviour dispatches on the HELD duty ({@self duty-to ?org [k <duty>]}), never
; on job kind or rank.
;
; level_rank: the level-rung ladder as a scalar (the seniority score component;
; head-ness is a job KIND, weighted separately in the argmax score).
; ----------------------------------------------------------------------------

; A duty is the TASK it entails, named by that task's label: the held-duty belief
; {@self duty-to ?org <duty>} carries it, and behaviour dispatches on it by equality.
(define-table org_duties
  (fields kind duty)
  (record (kind [k org]) (duty [k dismiss]))
  (record (kind [k org]) (duty [k promote-staff]))
  (record (kind [k org]) (duty [k recruit-staff])))

(define-table level_rank
  (fields level rank)
  (record (level [k trainee])    (rank 0))
  (record (level [k apprentice]) (rank 1))
  (record (level [k junior])     (rank 2))
  (record (level [k regular])    (rank 3))
  (record (level [k senior])     (rank 4)))
