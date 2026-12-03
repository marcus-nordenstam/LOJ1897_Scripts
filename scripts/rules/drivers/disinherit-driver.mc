; ----------------------------------------------------------------------------
; Disinheriting an heir, pursued. An intent to disinherit ?heir ({@self intent {@self disinherit
; ?heir}}) - a father's terms carried out - is the disinherit task (tasks/disinherit-task.mc), which
; rewrites his will and tells ?heir. The task concluding /succ ends the intent.
; ----------------------------------------------------------------------------

(driver {@self intent {@self disinherit ?heir}}:?intent
  (effects (maintain-proposal {@self disinherit ?heir} /quit-trying-on-fail)))
