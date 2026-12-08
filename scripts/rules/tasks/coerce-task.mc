; ----------------------------------------------------------------------------
; coerce ?victim - press a threat on the victim: reach him and SAY it aloud, a conditional he
; adopts and anyone in earshot hears - pay me by the deadline or I expose you:
; {@self terms ?victim (consequence -{?victim pay @self /succ /during <told to deadline>}
; {@self expose ?victim} <deadline>)}, the deadline the whole day the grace ends on. Said, @self
; holds the same threat as his commitment (intenders/terms-intender.mc carries it out,
; thinks/terms-think.mc lets it lapse). The deadline and window ride the running task, so the
; threat he holds names the window he spoke. The deed is recorded by method - blackmail when
; @self holds leverage, else threaten_violence.
; ----------------------------------------------------------------------------


(task {@self coerce ?victim}:?coerce
  (belief-timeout 30 min)
  (track-skill-level [k illicit])
  (tar [k human] @object)
  (aux ?)
  (construed-act coercion-act wrong-act)
  (flags reportable-crime happening blackmailable)
  (and
    (try
      (role ?vhome {?victim home ?vhome}
        (when (and (not (spatial ?victim co-located @self))
                   (unknown (spatial ?victim space))))
        (effects (maintain-proposal {@self enter-building ?vhome}))))
    (try
      (when (and (or (spatial ?victim co-located @self) (spatial ?victim space))
                 -{@self terms ?victim ?}))
      (declare-utility always-pick)
      (effects
        (if (not (bb-any ?coerce bbk-deadline))
            (then (bind (time seconds) ?told)
                  (bind (day-interval (+ ?told (seconds k-threat-grace-days d))) ?due)
                  (bb-write ?coerce bbk-deadline ?due)
                  (bb-write ?coerce bbk-window (between ?told ?due))
                  (bb-write ?coerce bbk-price (price-to k-blackmail-coins ?victim))))
        (bind (bb-read ?coerce bbk-deadline) ?deadline)
        (bind (bb-read ?coerce bbk-window) ?window)
        (bind (bb-read ?coerce bbk-price) ?price)
        (maintain-intent
          {@self intent {@self SAY (msg /utterable
                        {@self terms ?victim
                          (consequence -{?victim pay @self <a-coin-pile ?price> /succ /during ?window} {@self expose ?victim} ?deadline)})
                      ?victim}})))
    (try
      (belief {@self SAY (msg {@self terms ?victim ?}) ?victim /succ /caused_by ?coerce}
        (effects
          (bind (bb-read ?coerce bbk-deadline) ?deadline)
          (bind (bb-read ?coerce bbk-window) ?window)
          (bind (bb-read ?coerce bbk-price) ?price)
          (begin-belief {@self terms ?victim
                          (consequence -{?victim pay @self <a-coin-pile ?price> /succ /during ?window} {@self expose ?victim} ?deadline)})
          (record-crime @self ?victim
                        (flip (not (empty (exposable-deeds ?victim)))
                              blackmail threaten_violence)
                        coerce @u @u)
          (bb-clear ?coerce bbk-deadline)
          (bb-clear ?coerce bbk-window)
          (bb-clear ?coerce bbk-price)
          (set-outcome ?coerce /succ))))
    (try
      (role ?victim {?victim condition [k dead]}
        (effects (set-outcome ?coerce /fail))))))

; k-threat-grace-days: the days a threat gives its victim before the coercer carries it out.
(define-const k-threat-grace-days 7)
