; ----------------------------------------------------------------------------
; stay-in-talk (drivers) - @self is in a talk while he holds his part in it,
; {?talk participant @self}: hail or take-up begins it, and it ends when he is alone in it, sees
; nobody else in it, or has taken his leave (thinks/talk-over-think.mc). Nothing he does keeps it.
; While anyone else is in it his body stays with them (tasks/attend-talk-task.mc) for every
; reason he has to, each its own bid on it:
;   - stay-want    : the talk itself, a want, while something is left to say in it (talked-out) -
;                    a man who has had his fill of company finds it costs him (act-utility);
;   - stay-obliged : each participant whose hail obliges him (obligation-hail), at the utility of taking that
;                    participant's hail up (hail-utility) - the keenest of them counts.
; Outbid, attending's closing says his goodbye, naming what outbid it; he leaves the talk only by a
; goodbye (tasks/say-goodbye-task.mc) or out of sight of the others.
; ----------------------------------------------------------------------------

(driver stay-want-driver
  (role ?talk {?talk participant @self}:?part
    (when (and (in-talk @self ?talk)
               (other-participant-in ?talk)
               (not (talked-out ?talk ?part))))
    (declare-utility want default)
    (effects (maintain-proposal {@self attend-talk ?talk} [/activity ?talk]))))

(driver stay-obliged-driver
  (role ?talk {?talk participant @self}
    (role ?participant (bb-public-members ?talk bbk-roster)
                 (neq ?participant @self)
                 (obligation-hail ?participant)
      (when (in-talk @self ?talk))
      (bind (hail-utility ?participant) ?utility)
      (declare-utility (utility-band ?utility) (utility-value ?utility))
      (effects (maintain-proposal {@self attend-talk ?talk} [/activity ?talk])))))

; (obligation-hail ?speaker) - a hail @self must take up however he feels: a law officer's, or one
; from a man he answers to.
(define-func obligation-hail (?speaker)
  (or (matches ?speaker <a-lawman>) (matches ?speaker <what-authority-over @self>)))

; (said-all ?talk) - nobody in ?talk has anything left to say, @self included. A man whose hail
; still stands in it, or the man it hails, has yet to say what he came for.
(define-func said-all (?talk)
  (if (substantial ?talk)
      (then (and (not (agenda-for ?talk))
                 (bb-public-none ?talk bbk-has-more)
                 (unsubstantial (bb-public-any ?talk bbk-hail))))
      (else @false)))

; (talked-out ?talk ?part) - nobody in ?talk has anything left to say (said-all), and a participant of it
; has said something to @self since he took his part ?part in it: a talk nothing has been said in
; yet is not over.
(define-func talked-out (?talk ?part)
  (bind @false ?heard)
  (if (said-all ?talk)
      (then
        (for-each ?line (bb-public-read-keys ?talk bbk-line)
          (if (and (neq ?line.subject @self) (eq ?line.auxiliary @self) (happened-since ?line ?part))
              (then (bind @true ?heard) (break))))))
  ?heard)
