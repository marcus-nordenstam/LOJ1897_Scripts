; ----------------------------------------------------------------------------
; stay-in-talk (drivers) - @self is in a talk while he holds his part in it,
; {?talk participant @self}: hail or take-up begins it, and it ends by the lull, by the act that outbid
; it beginning, when he is alone in it, or sees nobody else in it (thinks/talk-over-think.mc) - never by
; his goodbye. Nothing he does keeps it.
; While anyone else is in it his body stays with them (tasks/attend-talk-task.mc) for every
; reason he has to, each its own bid on it:
;   - stay-want    : the talk itself, a want, until it has fallen quiet (talked-out), worth most while
;                    his part in it is new (fresh-talk-value) - a man who has had his fill of company
;                    finds it costs him (act-utility);
;   - stay-obliged : each participant whose hail obliges him (obligation-hail) and whose hail of him he took
;                    up in it (took-up-in), at the utility of taking that hail up (hail-utility) - the
;                    keenest of them counts.
; Outbid, the act that outbid it says his goodbye first, naming itself (tasks/say-goodbye-task.mc), and
; his part ends as it begins.
; ----------------------------------------------------------------------------

(driver stay-want-driver
  (role ?talk {?talk participant @self}:?part
    (when (and (in-talk @self ?talk)
               (other-participant-in ?talk))
          (poll (not (talked-out ?talk ?part))))
    (declare-utility want (fresh-talk-value ?part))
    (effects (maintain-proposal {@self attend-talk ?talk} [/activity ?talk]))))

; (fresh-talk-value ?part) - what staying in the talk is worth to @self, his part ?part in it this old: the
; band's top while it is new, falling in k-talk-fresh-fade-steps even steps, the first at
; k-talk-fresh-full-minutes and the last, to its settled value, at k-talk-fresh-fade-minutes. Each step
; is a (passed ..), so the price turns at its instant whether or not anything else makes him think.
(define-func fresh-talk-value (?part)
  (bind (/ (* 60.0 (- k-talk-fresh-fade-minutes k-talk-fresh-full-minutes)) (- k-talk-fresh-fade-steps 1.0))
        ?gap)
  (bind (* 60.0 k-talk-fresh-full-minutes) ?mark)
  (bind 0.0 ?steps)
  (repeat k-talk-fresh-fade-steps
    (bind (+ ?steps (passed ?mark ?part)) ?steps)
    (bind (+ ?mark ?gap) ?mark))
  (- k-talk-fresh-value (* (/ ?steps k-talk-fresh-fade-steps) (- k-talk-fresh-value k-talk-settled-value))))
(driver stay-obliged-driver
  (role ?talk {?talk participant @self}:?part
    (role ?participant (bb-public-members ?talk bbk-roster)
                 (neq ?participant @self)
                 (obligation-hail ?participant)
                 (took-up-in ?talk ?participant)
      (when (in-talk @self ?talk))
      (bind (hail-utility ?participant) ?utility)
      (declare-utility (utility-band ?utility) (utility-value ?utility))
      (effects (maintain-proposal {@self attend-talk ?talk} [/activity ?talk])))))

; (took-up-in ?talk ?man) - @self came into the talk ?talk by taking ?man's hail of him up: a take-up of
; his that ended as his part in it began, or later.
(define-func took-up-in (?talk ?man)
  (bind (any {?talk participant @self}) ?part)
  (bind @false ?took)
  (if (is-belief ?part)
      (then (for-each ?take-up (every {@self take-up ?man /succ /ever})
              (if (>= (end-time ?take-up) (start-time ?part)) (then (bind @true ?took) (break))))))
  ?took)

; (obligation-hail ?speaker) - a hail @self must take up however he feels: a law officer's, or one
; from a man he answers to.
(define-func obligation-hail (?speaker)
  (or (matches ?speaker <a-lawman>) (matches ?speaker <what-authority-over @self>)))

; (talked-out ?talk ?part) - ?talk has fallen quiet: nothing has been said in it for
; k-talk-lull-minutes (lull-seconds). A hail standing in it keeps it open, and so does the player:
; a talk with him ends by his goodbye or his leaving.
(define-func talked-out (?talk ?part)
  (and (unsubstantial (bb-public-any ?talk bbk-hail))
       (not (player-in ?talk))
       (>= (lull-seconds ?talk ?part) (* 60.0 k-talk-lull-minutes))))

; (lull-seconds ?talk ?part) - the seconds since the last line said in ?talk, or since @self took his
; part ?part in it while its log holds none. A goodbye, and a goodbye bid back, break no lull.
(define-func lull-seconds (?talk ?part)
  (bind (elapsed /seconds /float ?part) ?lull)
  (bind @false ?said)
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (not (farewell-line ?line.target))
        (then
          (bind (elapsed /seconds /float ?line) ?since)
          (if ?said
              (then (bind (min ?lull ?since) ?lull))
              (else (bind ?since ?lull) (bind @true ?said))))))
  ?lull)

; (player-in ?talk) - the player is on ?talk's board.
(define-func player-in (?talk)
  (bind @false ?player)
  (for-each ?participant (talk-participants ?talk)
    (if (is-player ?participant)
        (then (bind @true ?player) (break))))
  ?player)
