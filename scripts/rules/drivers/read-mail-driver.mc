; ----------------------------------------------------------------------------
; want-read-mail-driver - the daily home post: at home, sweep the home mail once a day
; (tasks/read-mail-task.mc). A shortcut driver: it prepares the round - a home whose
; mail-stack @self does not know is searched first (find-thing) - and the task assumes the stack.
; The bout ends when the read-mail it maintains concludes, and the cooldown's expiry re-arms
; it a day later. The recruit officer's workplace post is the staffing duty's.
; ----------------------------------------------------------------------------

(driver want-read-mail-driver
  (cooldown 1 d try-until-succ)
  (declare-utility errand)
  (role ?home {@self home ?home}
    (and
      (try
        (role ?stk [k mail-stack] (within-place ?stk ?home) (select (policy first-match))
          (belief (spatial @self unit ?home)
            (when (>= (days-since-last <{@self read-mail ?home /succ}>:@o) 1))
            (effects (maintain-proposal {@self read-mail ?home})))))
      (try
        (role -?mail-stack [k mail-stack] (within-place ?mail-stack ?home))
        (belief (spatial @self unit ?home)
                    -{@self find-thing [k mail-stack] ?home /fail}
          (effects (maintain-proposal {@self find-thing [k mail-stack] ?home})))))))
