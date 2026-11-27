; ----------------------------------------------------------------------------
; hail ?partner - @self hails ?partner into a talk, from where ?partner would hear and see him say
; it (at-earshot-in-sight: he walks there before the hail begins), while ?partner stays put. It is
; the same hail at both levels of detail (funcs/talk.mc). It is made IN a talk, the one its opening
; goes into (what-talk-has-line): ?partner's when he is in one, where @self waits for its turn like anyone;
; else @self's own; else a new one the opening makes, on whose board neither goes. The opening said
; to its end IS the hail: that talk's record of ?partner says he is hailed, by @self (bbk-hail,
; boards/talk.mc), and the hail keeps that talk. ?partner answers it on
; that record, taken or turned-down, and @self clears it when his hail is over. It happens within the
; talk the two would talk in (talk-between, funcs/talk.mc): a talk of his hosts it only when it is
; that one, so a hail into another talk competes with his part in his own, and only by outbidding it
; takes him out of it (tasks/maintain-social-presence-task.mc). ?partner holds his part in it once he
; takes the hail up (tasks/take-up-task.mc), @self his once it is taken up. Nobody hails one who is not hailable, and every proposer gates on it.
; One man's hail stands on ?partner at a time, and on @self (sync, held from its start to its end),
; and a hail is one verbal act with the answers to one and with a response (exclusive-group
; verbal-act): no man hails beside another hail of his, while he answers one, or while he responds
; to a line (tasks/respond-task.mc). It is PREPARATION - an open talk is what his part in it needs -
; so only a driver proposes it.
; HOW IT OPENS (opening-transition). Hailed by ?partner before he has begun his own opening, he takes
; ?partner's hail up instead and his own is done: until then he has only made to hail, and his
; proposer letting go ends it. Else he says his opening and waits for the answer, whatever his
; proposer does from then: taken up, or ?partner hailing him back in the one talk they are in - two
; men who hail each other have each taken the other up - and the two talk. Taken up is taken up
; however it ends: a proposer that let go during the opening withdraws it the moment the opening is
; done (done-opening-transition), and its (cease ..) says it was taken up, whatever talk he was in.
; It fails when ?partner turns it down, when he can no longer answer it before it is taken up (asleep,
; or no seat left for the one who would join the other - a talk grown crowded meanwhile does not end it), or when
; no answer comes within the opening's give-up budget, from the instant he set out to hail - a hail
; always gets an answer, unless ?partner is in a crisis nothing pauses. Over without being taken up,
; it lets go of a new talk it made that nobody is on (let-go-talk).
; ----------------------------------------------------------------------------

(task {@self hail ?partner}:?hail
  (belief-timeout 15 min)
  (construed-act social-act)
  (category social (scope (talk-between ?partner)))
  (tar @excl [k human] @object)
  (exclusive-group verbal-act)
  (preparatory)
  (preconditions (at-earshot-in-sight ?partner))
  (failure-cond (or (hail-turned-down ?partner)
                    (not (hail-stands-for ?partner))))
  (sync hail @self ?partner)
  (init
    (check (is-a ?partner [k human]))
    (forget-turned-down ?partner))
  (cease
    (if (hail-accepted ?partner)
        (then
          (if (not (in-talk @self (hail-talk @self ?partner)))
              (then (join-talk (hail-talk @self ?partner) ?hail)))
          (set-outcome ?hail /succ)))
    (if (hail-turned-down ?partner)
        (then (note-turned-down ?partner)))
    (clear-hail ?partner)
    (clear-hail-in (bb-read ?hail talk))
    (let-go-talk (bb-read ?hail talk)))
  (opening-transition
    (give-up (k-hail-answer-minutes) min)
    (sequence
      (stage
        (effects
          (if (and (hailed-by ?partner) (not (hailing ?partner)) (not (saying-opening ?partner)))
              (then
                (if (take-up-into ?partner ?hail)
                    (then
                      (set-hail-state ?partner taken)
                      (set-outcome ?hail /succ))
                    (else (set-outcome ?hail /fail)))))))
      (stage
        (in-transition)
        (when (not (hailing ?partner)))
        (effects (maintain-intent {@self intent {@self SAY (formulaic [] opening-phrase greeting) ?partner}})))
      (stage
        (effects (bb-write ?hail talk (hail-talk @self ?partner))))
      (stage
        (when (or (hail-accepted ?partner) (hailed-by ?partner)))
        (effects
          (if (hailed-by ?partner)
              (then (set-hail-state ?partner taken)))
          (done-opening-transition ?hail)))))
  (try
    (lint-waive cacheable-read-in-when)
    (when (hail-accepted ?partner))
    (effects
      (join-talk (hail-talk @self ?partner) ?hail)
      (set-outcome ?hail /succ))))
