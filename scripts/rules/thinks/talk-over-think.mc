; ----------------------------------------------------------------------------
; talk-over (think). @self's part in a talk ends when he has said his leave-taking in it, or when he
; sees nobody else in it awake - left alone in it, or out of sight of the others: out of sight is out
; of the talk. While a hail stands in it, its hailer is coming into it, and only his leave-taking ends it.
; Nothing he does keeps his part: his body stays with the others for its own reasons
; (tasks/take-talk-spot-task.mc), and the talk outlasts anything that draws it away within sight.
; ----------------------------------------------------------------------------

(think talk-over
  (role ?talk {?talk participant @self}:?part {?talk venue ?}
    (preemptive-or
      (try
        (when (took-leave ?talk ?part))
        (effects (clear-participant ?talk)))
      (try
        (when (unsubstantial (bb-public-any ?talk bbk-hail))
              (poll (not (other-participant-in ?talk))))
        (effects (clear-participant ?talk)))
      (try
        (when (unsubstantial (bb-public-any ?talk bbk-hail))
              (poll (>= (elapsed /seconds ?part) k-notice-s))
              (poll (sees-nobody-in ?talk)))
        (effects (clear-participant ?talk)))
      ; He looks round once he has held his part k-notice-s, whatever else he is about.
      (try
        (when (poll (< (elapsed /seconds ?part) k-notice-s)))
        (effects (set-think-alarm (+ (time seconds) (- k-notice-s (elapsed /seconds ?part)))))))))

; (took-leave ?talk ?part) - ?talk's log holds a leave-taking @self said in it since he took his part
; ?part in it.
(define-func took-leave (?talk ?part)
  (bind @false ?took)
  (for-each ?line (bb-public-read-keys ?talk bbk-line)
    (if (and (eq ?line.subject @self)
             (leave-taking-line ?line.target)
             (happened-since ?line ?part))
        (then (bind @true ?took) (break))))
  ?took)

; (leave-taking-line ?msg) - ?msg takes leave of a talk, in any of the ways a man does.
(define-func leave-taking-line (?msg)
  (or (matches ?msg (formulaic leave-taking ?..))
      (matches ?msg (formulaic rebuff-leave-taking ?..))))

; (sees-nobody-in ?talk) - @self sees no other participant of ?talk he believes awake.
(define-func sees-nobody-in (?talk)
  (bind @true ?nobody)
  (for-each ?participant (talk-participants ?talk)
    (if (and (neq ?participant @self) (sees-awake ?participant))
        (then (bind @false ?nobody) (break))))
  ?nobody)

; (sees-awake ?man) - @self sees ?man, and does not believe him asleep or unconscious.
(define-func sees-awake (?man)
  (and (eq (visible ?man) @true)
       (unsubstantial (any {?man awareness [k asleep]}))
       (unsubstantial (any {?man awareness [k unconscious]}))))
