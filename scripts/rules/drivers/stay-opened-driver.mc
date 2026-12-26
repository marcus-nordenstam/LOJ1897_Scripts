; ----------------------------------------------------------------------------
; stay-opened (driver) - a talk @self opened by his hail holds him, from his hail's start, until he has
; said what he opened it for: while his intent to say that line stands, his body stays with the talk
; (tasks/attend-talk-task.mc) at that line's own price, so only something keener takes him out of it,
; with his goodbye. Staying is preparation for the line, never the line: the talk ending does not say it.
; ----------------------------------------------------------------------------

(driver stay-opened-driver {@self intent {@self SAY ?msg ?audience}}:?intent
  (role ?talk {?talk participant @self}
    (belief (in-talk @self ?talk)
            (opened-for ?talk ?intent))
    (effects (maintain-proposal {@self attend-talk ?talk} /preparatory /(activity ?talk)))))

; (opened-for ?talk ?intent) - @self opened ?talk, the talk he is in, by a hail ?intent made, from the
; moment his own hail is filed into it: the hail runs, or it has been taken up, while the line it wants
; said is still unsaid.
(define-func opened-for (?talk ?intent)
  (and (in-talk @self ?talk)
       (or (substantial (any {@self hail ? /(caused-by ?intent)}))
           (substantial (any {@self hail ? /succ /ever /(caused-by ?intent)})))))
