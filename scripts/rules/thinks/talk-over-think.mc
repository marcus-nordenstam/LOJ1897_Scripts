; ----------------------------------------------------------------------------
; talk-over (think). A TALK ENDS BY THE LULL OR BY BEING OUTBID, NEVER BY THE GOODBYE. @self's part in a
; talk ends when it has fallen quiet (talked-out) and its closing is done - presented,
; his plain goodbye said, or failed, or k-farewell-wait-s after he began it; unpresented at once - when the
; act that outbid it, which took its leave first (tasks/say-goodbye-task.mc), begins (left-by-act); when
; he is left alone in it; or, once he has held it k-notice-s, when he sees nobody else in it conscious: out of
; sight is out of the talk. A goodbye ends nothing: it is the closing's first step, or the preparation of
; the act he leaves for, and whatever becomes of it, it holds nobody in the talk. While a hail stands in
; it, its hailer is coming into it. Nothing he does keeps his part: his body stays with the others for
; its own reasons (tasks/attend-talk-task.mc), and the talk outlasts anything that draws it away within
; sight.
; ----------------------------------------------------------------------------

(think talk-over
  (role ?talk {?talk participant @self}:?part {?talk venue ?}
    (bind ?quiet-from (quiet-from ?talk ?part))
    (bind ?obliger-heard (obliger-heard ?talk))
    (preemptive-or
      (try
        (lod unpresented)
        (when (talked-out ?quiet-from ?obliger-heard))
        (effects (clear-participant ?talk)))
      (try
        (lod presented)
        (belief (not (leave-due ?talk)))
        (when (talked-out ?quiet-from ?obliger-heard))
        (effects (clear-participant ?talk)))
      (try
        (lod presented)
        (belief {@self say-goodbye ?talk @nothing}:?say-goodbye)
        (when (talked-out ?quiet-from ?obliger-heard)
              (>= (elapsed /seconds ?say-goodbye) k-farewell-wait-s))
        (effects (clear-participant ?talk)))
      (try
        (belief (left-by-act ?talk ?part))
        (effects (clear-participant ?talk)))
      (try
        (belief (unsubstantial (bb-public-any ?talk bbk-hail)) (not (other-participant-in ?talk)))
        (effects (clear-participant ?talk)))
      (try
        (belief (unsubstantial (bb-public-any ?talk bbk-hail)))
        (when (>= (elapsed /seconds ?part) k-notice-s))
        (belief (sees-nobody-in ?talk))
        (effects (clear-participant ?talk))))))

; (took-leave ?talk ?part) - ?talk's log holds a leave-taking @self said in it since he took his part
; ?part in it.
(define-func took-leave (?talk ?part)
  (bind ?took @false)
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (and (eq ?line.subject @self)
             (leave-taking-line ?line.target)
             (happened-since ?line ?part))
        (then (bind ?took @true) (break))))
  ?took)

; (leave-taking-line ?msg) - ?msg takes leave of a talk, in any of the ways a man does.
(define-func leave-taking-line (?msg)
  (matches ?msg (formulaic leave-taking ?..)))

; (farewell-line ?msg) - ?msg is a goodbye: a leave-taking, or a goodbye bid back to one.
(define-func farewell-line (?msg)
  (or (leave-taking-line ?msg) (matches ?msg (formulaic farewell-response))))

; (left-by-act ?talk ?part) - the act @self took his leave of ?talk for, since he took his part ?part in
; it, is under way: his goodbye naming it is over, said or not, and that act - of its label, done to the
; same parties - runs, or ran on after it (an act begun before it, whose leave he had still to take).
(define-func left-by-act (?talk ?part)
  (bind ?left @false)
  (for-each ?say-goodbye (every {@self say-goodbye ?talk ? /past})
    (bind ?for ?say-goodbye.auxiliary)
    (if (and (substantial ?for) (happened-since ?say-goodbye ?part) (act-under-way-since ?for ?say-goodbye))
        (then (bind ?left @true) (break))))
  ?left)

; (act-under-way-since ?act ?since) - an act of @self's of the act content relation ?act's label, done to its
; parties, runs, or came since ?since (happened-since: its end no earlier).
(define-func act-under-way-since (?act ?since)
  (bind ?label ?act.label)
  (bind ?target (act-field ?act.target))
  (bind ?aux (act-field ?act.auxiliary))
  (substantial (any {@self ?label ? ? /ever} (where (and (act-alike @o ?target ?aux)
                                 (or (eq (end-time @o) @ongoing) (happened-since @o ?since)))))))

; (sees-nobody-in ?talk) - @self sees no other participant of ?talk he believes conscious.
(define-func sees-nobody-in (?talk)
  (bind ?nobody @true)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self) (sees-conscious ?participant))
        (then (bind ?nobody @false) (break))))
  ?nobody)

; (sees-conscious ?man) - @self sees ?man, and does not believe him asleep or unconscious.
(define-func sees-conscious (?man)
  (and (eq (visible ?man) @true)
       (unsubstantial (any <asleep ?man>))
       (unsubstantial (any <unconscious ?man>))))
