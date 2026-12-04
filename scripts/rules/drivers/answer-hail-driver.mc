; ----------------------------------------------------------------------------
; answer-hail (driver). A hail - a (formulaic opening-phrase ..) said to @self to its end by a man
; in a talk (funcs/talk.mc) - is ALWAYS answered, and he gives ONE answer, decided by his reasons and
; proposed alone, never chosen among priced answers. The first that holds:
;   1. he means to speak to the hailer - a line of his to him, his own hail of him, a take-up begun:
;      he TAKES IT UP, his own call taken;
;   2. the hailer obliges him - an officer of the law, one he answers to (obligation-hail): he TAKES IT UP;
;   3. he is averse to him (averse-hailer): he REBUFFS him - the retort when he despises him or is
;      less polite than k-rebuff-politeness, else the curt refusal;
;   4. he has had his fill of company: the WEARY refusal;
;   5. he is out on a pursuit, an errand or an agenda of his own (taken-away-by): the BUSY refusal,
;      naming it, and he owes the hailer a hail of his own (tasks/turn-down-task.mc);
;   6. else he TAKES IT UP. A man about something nearby answers as he goes: the take-up is a word,
;      and his attending keeps the two together (tasks/take-talk-spot-task.mc).
; The answer is a decision made, so it bids unbeatable (CLAUDE.md, the utility bands). Taking up is
; tasks/take-up-task.mc, turning down tasks/turn-down-task.mc, and once begun either finishes. A man
; in a talk answers as a line of it: the hail was made in his talk, and taking it up brings the hailer in.
; The hail is the record of him on the board of the talk he was hailed in (bbk-hail, boards/talk.mc):
; he answers while it says hailed. A man he is hailing himself he does not answer: two men who hail
; each other have each taken the other up (tasks/hail-task.mc).
; ----------------------------------------------------------------------------

; Below this politeness a man retorts to a hailer he is averse to rather than refusing him curtly.
(define-const k-rebuff-politeness 0.5)

; (averse-hailer ?speaker) - @self is averse to ?speaker, who holds no office and is not one he answers to.
(define-func averse-hailer (?speaker)
  (and (averse-to ?speaker) (not (obligation-hail ?speaker))))

; (retorts-to ?speaker) - @self answers ?speaker's hail with a retort: he despises him, or is not polite.
(define-func retorts-to (?speaker)
  (any {@self politeness ?politeness=0.5})
  (or (substantial (any {@self despise ?speaker})) (< ?politeness k-rebuff-politeness)))

; (means-to-speak-to ?speaker) - @self means to speak to ?speaker himself: a line to him intended that
; is none of a hail's own (hail-own-intent, funcs/talk.mc) - his refusal of the hail is his answer, not a
; reason to take it up - a hail of him proposed or running, or a take-up of his hail begun.
(define-func means-to-speak-to (?speaker)
  (or (not (empty (every {@self intent {@self SAY ? ?speaker}} (where (not (hail-own-intent @o))))))
      (proposed {@self hail ?speaker})
      (substantial (any {@self hail|take-up ?speaker}))))

; (taken-away-by) - a running pursuit of @self's, the errand or agenda he is out on; @nothing when none is.
(define-func taken-away-by ()
  (bind @nothing ?away)
  (for-each ?act (every {@self ? ? /pres} (where (and (is-act @o) (top-act @o))))
    (if (in-exclusive-group ?act pursuit)
        (then (bind ?act ?away) (break))))
  ?away)

(driver answer-hail-driver
  (role ?talk (bb-public-every ?talk bbk-hail @self)
    (role ?speaker (bb-public-read-rec ?talk bbk-hail @self hailer)
      (when (and (hailed-in ?talk) (may-answer ?speaker)))
      (preemptive-or
        (try
          (when (or (means-to-speak-to ?speaker) (obligation-hail ?speaker)))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self take-up ?speaker})))
        (try
          (when (and (averse-hailer ?speaker) (retorts-to ?speaker)))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic rebuff)} /quit-trying-on-fail)))
        (try
          (when (averse-hailer ?speaker))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic refusal busy)} /quit-trying-on-fail)))
        (try
          (when (substantial (any {@self company [k crowded]})))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic refusal weary)} /quit-trying-on-fail)))
        (try
          (bind (taken-away-by) ?away)
          (when (substantial ?away))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic refusal (under-way ?away))} /quit-trying-on-fail)))
        (try
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self take-up ?speaker})))))))
