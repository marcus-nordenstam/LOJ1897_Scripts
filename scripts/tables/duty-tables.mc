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
  (record (kind org) (duty dismiss))
  (record (kind org) (duty promote-staff))
  (record (kind org) (duty recruit-staff)))

(define-table level_rank
  (fields level rank)
  (record (level trainee)    (rank 0))
  (record (level apprentice) (rank 1))
  (record (level junior)     (rank 2))
  (record (level regular)    (rank 3))
  (record (level senior)     (rank 4)))
