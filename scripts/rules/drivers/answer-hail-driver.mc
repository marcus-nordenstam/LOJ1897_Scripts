; ----------------------------------------------------------------------------
; answer-hail (driver). A hail - a (formulaic opening-phrase ..) said to @self to its end by a man
; in a talk (funcs/talk.mc) - is ALWAYS answered: taken up or turned down. Every answer he could give
; is proposed while he is hailed, each at the utility its own reasoning gives it, and task selection
; picks the one he gives: the answers are one verbal act with the hail (exclusive-group verbal-act), so
; he gives one of them, and never beside a hail of his own.
;   take-up     - taking the talk up (tasks/take-up-task.mc), at the hail's utility (hail-utility),
;                 what talking with ?speaker is to him on it (act-utility);
;   busy        - "I can't talk right now because ..": what he has under way, as courteous as he is;
;   curt        - "I can't stop now": the answer of last resort, at the band's floor - never dropped,
;                 so there is always an answer to give;
;   weary       - "I have had my fill of company", when he is crowded;
;   rebuff      - a retort to a man he despises and does not answer to, above taking him up.
; Taking it up wins whenever it can run and is worth more than turning him down; when something keener
; holds him, it casts no vote and the keenest refusal goes. Turning down is tasks/turn-down-task.mc,
; and once begun either answer finishes (uninterruptable). A man in a talk answers as a line of it:
; taking the hailer up brings him into that talk, and turning him down is said over his shoulder and
; neither ends it.
; The hail is the record of him on the board of the talk he was hailed in (bbk-hail,
; boards/talk.mc), at both levels of detail: he is cast on that talk and on the man its record names
; as his hailer, and answers while it says hailed. A man he is hailing himself he does not answer:
; each of two men who hail each other has taken the other up (tasks/hail-task.mc). A man he only
; wants to hail - his hail of him proposed, kept from starting while the other's hail stands - he
; takes up whatever else he has going: his call is taken.
; ----------------------------------------------------------------------------

(include "../../macros/tunables.mc")

; What a refusal is worth, in the hail's band: a courteous one by his politeness, up to the first;
; a weary one when he has had his fill of company; a rebuff to a man he despises, above taking him up.
(define-macro k-courteous-refusal-value () 200.0)
(define-macro k-weary-refusal-value ()     300.0)
(define-macro k-rebuff-value ()            700.0)

; (turning-down ?speaker) - @self has begun turning down ?speaker's talk.
(define-func turning-down (?speaker)
  (substantial (any {@self turn-down ?speaker ?})))

(define-func may-answer (?speaker)
  (and (not (hailing ?speaker)) (in-shouting-distance ?speaker) (room-with ?speaker)))

; (busy-with) - the act @self has under way, the top of its chain, other than answering a hail; @nothing.
(define-func busy-with ()
  (bind @nothing ?busy)
  (for-each ?act (every {@self ? ? /pres} (where (and (is-act @o) (top-act @o))))
    (if (not (or (eq ?act.label take-up) (eq ?act.label turn-down)))
        (then (bind ?act ?busy) (break))))
  ?busy)

; (busy-reason) - what @self gives as keeping him from a hail: the talk he holds a part in, else what
; he has under way.
(define-func busy-reason ()
  (cond (case (in-talk @self (what-talk @self)) in_talk)
        (else (under-way (busy-with)))))

(define-func courteous-refusal-value ()
  (any {@self politeness ?politeness=0.5})
  (* (k-courteous-refusal-value) ?politeness))

(define-func weary-refusal-value () (k-weary-refusal-value))

(define-func rebuff-value () (k-rebuff-value))

(define-func despises (?speaker)
  (and (substantial (any {@self despise ?speaker})) (not (matches ?speaker <an-authority-over @self>))))

(driver answer-hail-driver
  (role ?talk (bb-public-every ?talk bbk-hail @self)
    (role ?speaker (bb-public-read-rec ?talk bbk-hail @self hailer)
      (when (and (hailed-in ?talk) (may-answer ?speaker)))
      (bind (hail-utility ?speaker) ?utility)
      (and
        (try
          (declare-utility (utility-band ?utility) (utility-value ?utility))
          (effects (maintain-proposal {@self take-up ?speaker})))
        ; A take-up he has begun is a yes already being said: he finishes it.
        (try
          (belief {@self take-up ?speaker}
            (declare-utility unbeatable)
            (effects (maintain-proposal {@self take-up ?speaker}))))
        ; A hail from the man he wants to hail himself is his own call taken: he takes him up.
        (try
          (when (proposed {@self hail ?speaker}))
          (declare-utility unbeatable)
          (effects (maintain-proposal {@self take-up ?speaker})))
        (try
          (when (or (in-talk @self (what-talk @self)) (substantial (busy-with))))
          (bind (busy-reason) ?reason)
          (declare-utility (utility-band ?utility) (courteous-refusal-value))
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic [] refusal ?reason)} /quit-trying-on-fail)))
        (try
          (declare-utility (utility-band ?utility) fallback)
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic [] refusal busy)} /quit-trying-on-fail)))
        (try
          (when (substantial (any {@self company [k crowded]})))
          (declare-utility (utility-band ?utility) (weary-refusal-value))
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic [] refusal weary)} /quit-trying-on-fail)))
        (try
          (when (despises ?speaker))
          (declare-utility (utility-band ?utility) (rebuff-value))
          (effects (maintain-proposal {@self turn-down ?speaker (formulaic [] rebuff)} /quit-trying-on-fail)))))))
