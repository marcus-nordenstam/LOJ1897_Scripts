; ----------------------------------------------------------------------------
; Marriage, pursued. An intent to wed ({@self intent {@self wed ?partner}}) comes from the groom's
; matching intenders (intenders/betrothal-intender.mc, advantageous-match-intender.mc,
; love-match-intender.mc), from honouring a betrothal on both sides (intenders/wed-intender.mc)
; and from a founding match. The man proposes; the woman plans the wedding at her home and
; invites him to it; on its day each weds at it (tasks/wed-task.mc). Marrying ends the intent
; with its intenders.
; ----------------------------------------------------------------------------


(driver {@self intent {@self wed ?partner}}:?intent
  (preemptive-or
    (try
      (belief {@self gender [k male]}
                  -{@self fiancee ?partner}
        (effects (maintain-proposal {@self propose-marriage ?partner}))))
    (try
      (role ?occ [k wedding] {?occ host @self}
                 -{@self invite-guest ?partner ?occ /succ}
        (effects (maintain-proposal {@self invite-guest ?partner ?occ} /quit-trying-on-fail))))
    (try
      (role ?occ [k wedding] {?occ host @self} {?occ held-on ?held-on}
        (when (due ?held-on k-attend-prep-lead 0))
        (effects (maintain-proposal {@self wed ?partner} [/activity ?occ]))))
    (try
      (role ?occ [k wedding] {?partner invite-guest @self ?occ /succ} {?occ held-on ?held-on}
        (when (due ?held-on k-attend-prep-lead 0))
        (effects (maintain-proposal {@self wed ?partner} [/activity ?occ]))))
    (try
      (belief {@self gender [k female]}
                  {@self fiancee ?partner}
                  -{@self plan-occasion [k wedding] ? /succ}
                  -{^wedding host @self}
        (effects (maintain-proposal {@self plan-occasion [k wedding] (occasion-date-ahead k-wedding-lead-months)}))))))

(define-const k-wedding-lead-months 5)       ; months between planning a wedding and its day
