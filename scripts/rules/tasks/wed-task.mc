; ----------------------------------------------------------------------------
; wed ?partner - the marriage is an EXCHANGE of vows at their wedding: each says his own vow,
; {@self spouse ?partner}, to the other and hears the other's said to him, and holds himself
; married once he has said his AND heard hers - his own memory of both lines. Getting into the
; talk (the hail, its opening) is only getting there; no line but the vow is the vow. The
; wedding is the couple's own - the one @self organizes, or the one ?partner invited him to - and
; the task gets him to its venue, a building or a unit, and has him speak there. Married, the
; bride comes to live in her husband's home (wed-into-home).
; ----------------------------------------------------------------------------

(include "../../macros/occasion-macros.mc")

(task {@self wed ?partner}:?wed
  (belief-timeout 3 h)
  (category occasion)
  (success-cond (substantial (any {@self spouse ?partner})))
  (hosts social reply occasion enter-talk)
  (tar [k human] @object)
  (role ?occ [k wedding] {?occ hours ?start ?end} {?occ venue ?venue}
             (or {?occ host @self} {?partner invite-guest @self ?occ /succ})
             (select (policy first-match))
    (and
      (try
        (effects (set-occasion-alarm ?start)))
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?}
                    (within-place @self ?venue)
                    (spatial ?partner co-located @self)
                    -{@self SAY (msg ? {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
          (when (hours (- ?start (attend-prep-lead)) ?end))
          (effects (maintain-intent {@self intent {@self SAY (msg /utterable [] {@self spouse ?partner}) ?partner}}))))
      ; Both at the venue in different rooms, the one invited goes into the room he knows the other
      ; is in; the host waits, so the two never cross.
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?} -{?occ host @self}
                    (within-place @self ?venue)
                    (within-place ?partner ?venue)
                    -{@self SAY (msg ? {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
          (bind (spatial ?partner space) ?room)
          (when (and (hours (- ?start (attend-prep-lead)) ?end)
                     (substantial ?room)
                     (not (spatial ?partner co-located @self))))
          (effects (maintain-proposal {@self enter-room ?room}))))
      ; At the venue without knowing the other is there, the one invited looks for her there: the
      ; host waits at her own wedding.
      (try
        (lint-waive task-no-preparation)
        (belief {@self fiancee ?partner} -{@self spouse ?} -{?occ host @self}
                    (within-place @self ?venue)
                    (not (within-place ?partner ?venue))
                    -{@self SAY (msg ? {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
          (when (hours (- ?start (attend-prep-lead)) ?end))
          (effects (maintain-proposal {@self find-person ?partner ?venue}))))
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?}
                    (not (within-place @self ?venue))
          (when (hours (- ?start (attend-prep-lead)) ?end))
          (effects (maintain-proposal {@self enter-building ?venue}))))
      ; Her vow is remembered as she said it, to him: "I am your spouse".
      (try
        (lint-waive say-search)
        (belief {@self SAY (msg ? {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
                    -{@self spouse ?}
          (role ?partner {?partner SAY (msg ? {@i spouse @you}) @self /past}
            (effects
              (bind (kin-label spouse ?partner) ?bond)
              (begin-belief {@self ?bond ?partner})
              (if (substantial (any {@self gender [k female]}))
                  (then (wed-into-home ?partner))))))))))
