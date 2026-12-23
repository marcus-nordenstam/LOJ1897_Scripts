; ----------------------------------------------------------------------------
; flirt-fancy-driver (driver) - in a talk with someone he fancies (bbk-room-fancy, his reading of the
; room as he joined it: thinks/read-the-room-think.mc), @self pays her his compliment
; (tasks/flirt-task.mc). A flirt said to him is answered by the respond driver.
; ----------------------------------------------------------------------------

(driver flirt-fancy-driver
  (role ?talk {?talk participant @self}
    (role ?partner {@self fancy|desire|crave ?partner}:?fancy
                   (substantial (bb-read-rec @self bbk-room-fancy ?partner /at))
      (when (and (in-talk @self ?talk) (in-talk ?partner ?talk) (not (flirted-in ?talk))
                 (not (averse-to ?partner))))
      (declare-utility want (above catch-up))
      (effects (maintain-proposal {@self flirt ?partner ?talk} /(caused-by ?fancy)
                                  /(cost (pursuit-cost ?partner)))))))
