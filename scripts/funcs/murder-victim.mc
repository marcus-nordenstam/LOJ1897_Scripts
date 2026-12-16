; ----------------------------------------------------------------------------
; murder-victim (define-func /murder-victim) - the body a host presents as the town's murder when it
; restores a world or its watch gives up: the man murdered most lately, by when he was marked dead, else
; one murdered at no known instant, else any man dead, else any man at all; @nothing in a world
; of none.
; ----------------------------------------------------------------------------
(define-func /murder-victim murder-victim ()
  (bind @nothing ?mv-dated)
  (bind @nothing ?mv-undated)
  (bind @nothing ?mv-dead)
  (bind @nothing ?mv-living)
  (bind -1 ?mv-days-since)
  (for-each ?mv-man (env-entities [k human])
    (cond (case (alive ?mv-man)
                (if (unsubstantial ?mv-living) (then (bind ?mv-man ?mv-living))))
          (else
            (if (unsubstantial ?mv-dead) (then (bind ?mv-man ?mv-dead)))
            (if (murdered ?mv-man)
                (then (if (unsubstantial ?mv-undated) (then (bind ?mv-man ?mv-undated)))
                      (if (substantial (attr-timestamp ?mv-man condition))
                          (then (bind (elapsed /days (attr-timestamp ?mv-man condition)) ?mv-since)
                                (if (or (< ?mv-days-since 0) (< ?mv-since ?mv-days-since))
                                    (then (bind ?mv-man ?mv-dated) (bind ?mv-since ?mv-days-since))))))))))
  (cond (case (substantial ?mv-dated) ?mv-dated)
        (case (substantial ?mv-undated) ?mv-undated)
        (case (substantial ?mv-dead) ?mv-dead)
        (else ?mv-living)))

; (murdered ?body) - ?body died by another's hand: of violence, poison among it.
(define-func murdered (?body)
  (and (substantial (attr ?body death-cause)) (is-a (attr ?body death-cause) [k violence])))
