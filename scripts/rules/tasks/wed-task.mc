; ----------------------------------------------------------------------------
; wed ?partner - speak the vow to the betrothed at their wedding: the one physical act - speech -
; by which the marriage is made ({@self spouse ?partner} said to him). The vower holds it from
; the moment he has said it; the partner HEARS and adopts it (spouse-reciprocate,
; thinks/attend-think.mc), no fiat cross-mind write. The wedding is the couple's own - the one
; @self organizes, or the one ?partner invited him to - and the task gets him to its venue, a
; building or a unit, and has him speak there.
; ----------------------------------------------------------------------------

(include "../../macros/occasion-macros.mc")

(task {@self wed ?partner}:?wed
  (belief-timeout 3 h)
  (category occasion)
  (success-cond (substantial (any {@self spouse ?partner})))
  (hosts social reply occasion enter-talk)
  (tar [k human] @object)
  (role ?occ [k wedding] {?occ hours ?start ?end} {?occ venue ?venue}
             (or {@self organize ?occ} {?partner invite @self ?occ})
             (select (policy first-match))
    (and
      (try
        (effects (set-occasion-alarm ?start)))
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?}
                    (within-place @self ?venue)
                    (spatial ?partner co-located @self)
                    -{@self SAY ? ?partner /succ /caused_by ?wed}
          (when (hours (- ?start (attend-prep-lead)) ?end))
          (effects (maintain-intent {@self intent {@self SAY (msg /utterable [] {@self spouse ?partner}) ?partner}}))))
      ; Both at the venue in different rooms, the one invited goes into the room he knows the other
      ; is in; the one who organized waits, so the two never cross.
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?} -{@self organize ?occ}
                    (within-place @self ?venue)
                    (within-place ?partner ?venue)
                    -{@self SAY ? ?partner /succ /caused_by ?wed}
          (bind (spatial ?partner space) ?room)
          (when (and (hours (- ?start (attend-prep-lead)) ?end)
                     (substantial ?room)
                     (not (spatial ?partner co-located @self))))
          (effects (maintain-proposal {@self enter-room ?room}))))
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?}
                    (not (within-place @self ?venue))
          (when (hours (- ?start (attend-prep-lead)) ?end))
          (effects (maintain-proposal {@self enter-building ?venue}))))
      (try
        (belief {@self SAY ? ?partner /succ /caused_by ?wed}
                    -{@self spouse ?}
          (effects
            (bind (kin-label spouse ?partner) ?bond)
            (begin-belief {@self ?bond ?partner})))))))
