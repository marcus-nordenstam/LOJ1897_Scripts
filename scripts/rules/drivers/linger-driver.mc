; ----------------------------------------------------------------------------
; linger-driver - a man lingering at a meal as its diner (thinks/linger-think.mc) attends it: his body
; stays at its table (tasks/attend-task.mc) while he lingers. It bids at the floor of a want, so
; anything he wants more takes him away and ends it.
; ----------------------------------------------------------------------------

(driver linger-driver
  (belief {@self satiety [k sated]}:?satiety
    (belief ?part {@self take-part ? [k diner]}:?part
      (declare-utility want fallback)
      (effects (maintain-proposal {@self attend ?part.target} /quit-trying-on-fail [/activity ?part.target])))))
