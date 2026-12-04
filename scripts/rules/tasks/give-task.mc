; ----------------------------------------------------------------------------
; give ?thing ?recipient - hand a thing to a person. @self takes it if he does not hold it, then
; holds it out (PRESENT, which says so on the recipient's public bb) and waits facing him (AWAIT),
; both for as long as he holds it or the recipient is receiving.
; The recipient answers with RECEIVE, `receiving` on @self's public bb, comes within reach and takes
; it. The give lasts as long as he is receiving: once that signal is gone, the give is done if the
; thing has left @self's hand, and called off if it has not. A thing still in his hand
; k-give-held-out-minutes after he held it out - the recipient never answered, or never came for it -
; is not going to be taken: the give is called off. The ended {@self give ?thing ?recipient} belief IS
; the give memory.
; ----------------------------------------------------------------------------

(define-const k-give-held-out-minutes 5)

(task {@self give ?thing ?recipient}:?give
  (belief-timeout 5 min)
  (tar @excl [k physical-object] @object)
  (aux [k human] @object)
  (and
    (try
      (belief -{@self PRESENT ?recipient ? /caused_by ?give /ever}
        (when (and (!= (spatial ?thing held-by) @self)
                   (!= (spatial ?thing held-by) ?recipient)))
        (effects (maintain-proposal {@self take ?thing}))))
    (try
      (when (or (= (spatial ?thing held-by) @self)
                (bb-public-any @self bbk-receiving ?recipient))
            (latch-eval (spatial ?thing gripped-by): ?hand))
      (effects (maintain-proposal {@self PRESENT ?recipient ?hand})
               (maintain-proposal {@self AWAIT ?recipient})))
    (sequence
      (stage
        (when (bb-public-any @self bbk-receiving ?recipient)))
      (stage
        (when (bb-public-none @self bbk-receiving ?recipient))
        (effects
          (if (= (spatial ?thing held-by) @self)
              (then (set-outcome ?give /fail))
              (else (set-outcome ?give /succ))))))
    (try
      (belief ?PRESENT {@self PRESENT ?recipient ? /caused_by ?give}:?PRESENT
        (when (= (spatial ?thing held-by) @self)
              (due (after (+ (start-time ?PRESENT) (seconds k-give-held-out-minutes min))) 0 0))
        (effects (set-outcome ?give /fail))))
    (try
      (role ?recipient {?recipient condition [k dead]}
        (effects (set-outcome ?give /fail))))))
