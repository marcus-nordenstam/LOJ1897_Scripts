; ----------------------------------------------------------------------------
; gathering - the occasion / ceremony keystone.
;
; The two planning drivers only DECIDE: staging the occasion is the plan-occasion TASK's work.
; The day rides on the act clause, so they propose two DIFFERENT acts the one task serves: months
; out for the formal dinner party, today for the impromptu supper. The invitations are raised by
; want-invite-guest-driver, one invite-guest per friend while the day is far enough out.
;
; Attendance: the host's rung reads {?occ host @self}, which plan-occasion mints; a guest's reads
; {<host> invite-guest @self <occ> /succ}, which he holds once he has READ the invitation.
; ----------------------------------------------------------------------------


; The host's planning decision (think). ~2% of grown NPCs each month decide to
; throw a dinner party at home, set about three months ahead.
(driver plan-occasion-driver
  (cooldown 1 m try-once)
  (rng-stream behaviour)
  (belief {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
    (when (latch-eval (chance 0.02)))
    (declare-utility want)
    (effects (maintain-proposal {@self plan-occasion [k dinner-party] (occasion-date-ahead k-dinner-lead-months)}))))

; An IMPROMPTU supper: the same staging, set for THIS month. Nobody is written to - the
; post could not arrive in time - so it reaches only whoever is already there. Reaching
; them is not wired: no co-presence op survives, and an occasion is a nameless abstract
; object that cannot be named in an uttered msg either, so today the host stages a supper only
; he knows about.
(driver plan-impromptu-supper-driver
  (cooldown 1 m try-once)
  (rng-stream behaviour)
  (belief {@self age-band [k youth|young-adult|middle-aged|mature|elderly]}
    (when (latch-eval (chance 0.015)))
    (declare-utility want)
    (effects (maintain-proposal {@self plan-occasion [k dinner-party] (time date)}))))

; ONE invitation per friend outside his own household - a wife or a brother he lives with who is
; also his friend is no guest at his table - while the day is far enough out for the post to arrive: a
; supper THIS month is not something you write to a man about, so a same-month occasion
; posts nothing and reaches only whoever is already there. A guest whose home @self
; cannot place gets no letter - there is nowhere to send it. His concluded
; {@self invite-guest <guest> <occ> /succ} is what takes each friend off this list.
; ONE LETTER AT A TIME. The ?guest role admits every friend still uninvited, so without
; the lock the whole list is raised at once - and every one of them wants its own
; {@self CREATE-ENTITY [k invitation-letter]}, which is the SAME act for all of them.
; They would share one letter and all but one would wait for ever on a postlude that
; ran for somebody else. A man pens one invitation, posts it, and then writes the next.
; The lock rather than a (proposed ..) gate: a rule may not gate on the absence of the
; very thing it mints, or the promoted task fells its own proposal.
(driver want-invite-guest-driver
  (lock)
  (role ?occ {?occ host @self}
             {?occ held-on ?held-on}
    (role ?guest {@self friend ?guest}
                 {?guest home ?}
                 -{@self invite-guest ?guest ?occ /succ}
      (when (held-after-today ?held-on) (not (same-household ?guest)))
      (declare-utility errand)
      (effects (maintain-proposal {@self invite-guest ?guest ?occ} /quit-trying-on-fail)))))

(define-const k-dinner-lead-months 3)       ; months between planning a dinner party and its day

(define-func date-after-today (?d)
  (not (or (date-is-today ?d) (date-before-today ?d))))

(define-func held-after-today (?held-on)
  (date-after-today (date (held-on-start ?held-on))))

; (same-household ?person) - ?person is of @self's household.
(define-func same-household (?person)
  (bind (household-of @self) ?mine)
  (and (is-object ?mine) (eq (household-of ?person) ?mine)))
