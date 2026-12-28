; ----------------------------------------------------------------------------
; want-to-know-driver - wondering about a fact, and knowing a man who could tell him it (askable,
; funcs/talk.mc) - one he is talking with, or may hail, wherever he is - @self sets out to find it
; out (tasks/find-out-task.mc), caused by the wondering; finding out is what seeks the man out and
; asks him. The task is done when he knows; the wondering ends then too, as every answered wonder
; does. A man who turned his hail down is asked once he seeks @self out. Whom he asks
; is find-out's to choose: this needs only one such man, so it casts the first of the few the fact
; brings to mind (who-could-know).
; ----------------------------------------------------------------------------

(driver want-to-know-driver
  (belief ?wonder {@self wonder ?fact}:?wonder
    (role ?who (who-could-know ?fact)
               <a-human ?who>
               (would-ask ?who ?fact)
               (initially (could-ask ?who ?fact))
               (select (policy first-match))
      ; Learning a thing one wonders about beats settling into a leisure hour.
      (declare-utility want (above rest))
      (effects (maintain-proposal {@self find-out ?fact} /(caused-by ?wonder))))))
