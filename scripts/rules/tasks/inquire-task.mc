; ----------------------------------------------------------------------------
; inquire ?partner ?qs - the INQUIRY dialogue task: @self asks ?partner the question ?qs because he
; needs the fact it searches, and waits for the reply. Asked about what ?partner just said in their
; talk, the question answers that line (prompting-line), as a reply does. It succeeds when ?partner has replied to it
; - the fact, or "I don't know", which the hearing adopts as ?partner not knowing it
; (funcs/speech.mc). A question put in a talk that is over before he replies is put again in the next
; (asked-in-our-talk), the say driver seeking him out for it. Proposed by find-out (tasks/find-out-task.mc).
; ----------------------------------------------------------------------------

(task {@self inquire ?partner ?qs}:?inquire
  (belief-timeout 15 min)
  (category social (scope (talk-with ?partner)))
  (hosts reply enter-talk)
  (tar @excl [k human] @object)
  (aux ?)
  (and
    (try
      (belief {@self SAY (qs ?..) ?partner /succ /caused_by ?inquire}:?SAY
        (when (replied ?partner ?SAY))
        (effects (set-outcome ?inquire /succ))))
    (try
      (when (poll (not (asked-in-our-talk ?partner ?inquire)))
            (substantial (prompting-line ?partner ?qs)))
      (effects
        (bind (as-reply-to ?qs (prompting-line ?partner ?qs)) ?question)
        (maintain-intent {@self intent {@self SAY ?question ?partner}})))
    (try
      (when (poll (not (asked-in-our-talk ?partner ?inquire)))
            (unsubstantial (prompting-line ?partner ?qs)))
      (effects
        (bind (inquiry-in-context ?partner ?qs) ?question)
        (maintain-intent {@self intent {@self SAY ?question ?partner}})))))
