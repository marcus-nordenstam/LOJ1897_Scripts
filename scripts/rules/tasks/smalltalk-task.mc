; ----------------------------------------------------------------------------
; smalltalk ?partner ?talk - the SMALLTALK dialogue task: in the talk ?talk @self remarks on
; the weather to ?partner (smalltalk-line, funcs/talk.mc), once a talk. It is spent, a
; success, when he has no remark left and his remark has its answer. Proposed by smalltalk-unease
; (drivers/smalltalk-driver.mc); a remark said to him is answered by the respond driver.
; ----------------------------------------------------------------------------

(task {@self smalltalk ?partner ?talk}:?smalltalk
  (belief-timeout 30 min)
  (lod presented)
  (construed-act chat-act)
  (tar @excl ^human)
  (aux ^talk)
  (and
    (try
      (bind ?remark (smalltalk-line ?talk))
      (belief (in-talk ?partner ?talk)
              (none <made-smalltalk @self ?partner ?smalltalk>)
              (substantial ?remark)
              (not (awaits-answer ?talk ?partner smalltalk)))
      (effects (maintain-intent {@self intent {@self SAY ?remark ?partner}})))
    (try
      (belief (unsubstantial (smalltalk-line ?talk)) (not (awaits-answer ?talk ?partner smalltalk)))
      (effects (set-outcome ?smalltalk /succ)))))
