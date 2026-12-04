; ----------------------------------------------------------------------------
; wed ?partner - the marriage is an EXCHANGE of vows at their wedding: each says his own vow,
; {@self spouse ?partner}, to the other and hears the other's said to him, and holds himself
; married once he has said his AND heard hers - his own memory of both lines. Getting into the
; talk (the hail, its opening) is only getting there; no line but the vow is the vow, and the wed
; act's /succ, never the words, makes the marriage. The
; wedding is the couple's own - the one @self organizes, or the one ?partner invited him to - and
; the task gets him to its venue, a building or a unit, and has him speak there. Married, the
; bride comes to live in her husband's home (wed-into-home).
; ----------------------------------------------------------------------------


(task {@self wed ?partner}:?wed
  (activity (wed-occasion ?partner))
  (belief-timeout 3 h)
  (success-cond (substantial (any {@self spouse ?partner})))
  (tar [k human] @object)
  (running-requirements (at-place (wedding-venue ?partner)))
  (role ?occ [k wedding] {?occ held-on ?held-on} {?occ venue ?venue}
             (or {?occ host @self} {?partner invite-guest @self ?occ /succ})
             (select (policy first-match))
    (and
      (try
        (effects (set-occasion-alarm (held-on-start-hour ?held-on))))
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?}
                    (within-place @self ?venue)
                    (spatial ?partner co-located @self)
                    -{@self SAY (msg {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
          (when (due ?held-on k-attend-prep-lead 0))
          (effects (maintain-intent {@self intent {@self SAY (msg /utterable {@self spouse ?partner}) ?partner}}))))
      ; Both at the venue in different rooms, the one invited goes into the room he knows the other
      ; is in; the host waits, so the two never cross.
      (try
        (belief {@self fiancee ?partner} -{@self spouse ?} -{?occ host @self}
                    (within-place @self ?venue)
                    (within-place ?partner ?venue)
                    -{@self SAY (msg {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
          (bind (spatial ?partner space) ?room)
          (when (and (due ?held-on k-attend-prep-lead 0)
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
                    -{@self SAY (msg {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
          (when (due ?held-on k-attend-prep-lead 0))
          (effects (maintain-proposal {@self find-person ?partner ?venue}))))
      ; Her vow is remembered as she said it, to him: "I am your spouse".
      (try
        (lint-waive say-search)
        (belief {@self SAY (msg {@self spouse ?partner}) ?partner /succ /caused_by ?wed}
                    -{@self spouse ?}
          (role ?partner {?partner SAY (msg {@i spouse @you}) @self /past}
            (effects
              (bind (kin-label spouse ?partner) ?bond)
              (begin-belief {@self ?bond ?partner})
              (if (substantial (any {@self gender [k female]}))
                  (then (wed-into-home ?partner)))
              (set-outcome ?wed /succ))))))))

; (wed-into-home ?husband) - @self, a bride, comes to live in ?husband's home and household, as
; spouse, when she knows where he lives and does not live there already.
(define-func wed-into-home (?husband)
  (bind (any {?husband home ?}) ?wh-lives)
  (if (and (substantial ?wh-lives) (unsubstantial (any {@self home ?wh-lives.target})))
      (then (take-home ?wh-lives.target spouse))))

; (wed-occasion ?partner) - the wedding @self weds ?partner at: the one he hosts or ?partner invited him
; to, or @nothing.
(define-func wed-occasion (?partner)
  (bind @nothing ?found)
  (for-each ?held (every {? venue ?})
    (bind ?held.subject ?occ)
    (if (and (is-a ?occ [k wedding])
             (or (substantial (any {?occ host @self}))
                 (substantial (any {?partner invite-guest @self ?occ /succ /ever}))))
        (then (bind ?occ ?found) (break))))
  ?found)

; (wedding-venue ?partner) - where @self weds ?partner: the venue of his wedding with her, or @nothing.
(define-func wedding-venue (?partner)
  (bind (wed-occasion ?partner) ?occ)
  (bind @nothing ?venue)
  (if (substantial ?occ)
      (then (bind (any {?occ venue ?}) ?held)
            (bind ?held.target ?venue)))
  ?venue)

; (held-on-start-hour ?held-on) - the hour a one-off occasion begins.
(define-func held-on-start-hour (?held-on)
  (hour (held-on-start ?held-on)))

; Wake at the window's opening, so an attendee busy elsewhere gets the chance to set out: on the hour
; itself, whatever second it is asked, so asking again books the one alarm.
(define-func set-occasion-alarm (?start)
  (set-think-alarm (- (+ (time seconds)
                         (seconds (minutes-until-hour (- ?start k-attend-prep-lead)) min))
                      (time second))))
