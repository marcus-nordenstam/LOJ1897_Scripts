; ----------------------------------------------------------------------------
; feel-charitable-driver - almsgiving is a virtue: a days-since-last-alms ramp x compassion, capped
; low, so it stays a rare leisure act and the uncompassionate never give. He gives at the
; church he knows nearest (tasks/give-charity-task.mc). The 20-day cooldown is the floor.
; ----------------------------------------------------------------------------


(driver feel-charitable-driver
  (cooldown 20 d try-until-succ)
  (belief {@self compassion ?compassion}
              {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?venue ^church-building (select (score (near @self ?venue)) (policy roulette unknown-last))
      (bind (last-of <{@self GIVE-ALMS /succ /ever}>:@o) ?last-alms)
      (when (>= (days-since ?last-alms) 20))
      (declare-utility want (* 10.0 (* ?compassion
                  (min (* (days-since-last-float <{@self GIVE-ALMS /succ /ever}>:@o) 0.8) 25.0))))
      (effects (maintain-proposal {@self give-charity ?venue})))))
