; ----------------------------------------------------------------------------
; Paying a man, pursued. An intent to pay ?payee ?count coins ({@self intent {@self pay ?payee
; ?count}}) - terms complied with, or a promise carried out - is pursued by going to him, finding him
; first when he does not know where he is (go-to's placed), which is its preparation, and paying him
; once he sees him near enough to be spoken to, while he carries the coins: the man paid comes the last
; steps to take them (tasks/give-task.mc). A man he went looking for and did not find he
; calls on again an hour later. The pay concluding /succ ends the intent.
; ----------------------------------------------------------------------------

; The hours after he failed to find the man he owes before he goes looking for him again.
(define-const k-pay-call-again-hours 1)

; (pay-call-again-since) - the hour before now, in which a call that found nobody keeps him from calling.
(define-func pay-call-again-since ()
  (after (- (time seconds) (seconds k-pay-call-again-hours h))))

(driver {@self intent {@self pay ?payee ?count}}:?intent
  (and
    (try
      (when (poll (not (and (near-enough [k talk-distance] ?payee) (visible ?payee))))
            (poll (none {@self go-to ?payee ? /fail /caused_by ?intent /during (pay-call-again-since)})))
      (effects (maintain-proposal {@self go-to ?payee [k talk-distance]} /preparatory)))
    (try
      (when (poll (near-enough [k talk-distance] ?payee))
            (poll (visible ?payee)))
      (effects (maintain-proposal {@self pay ?payee ?count} /keep-trying-on-fail
                 [/feasible (>= (carrying-cash-pile-count @self) ?count)])))))
