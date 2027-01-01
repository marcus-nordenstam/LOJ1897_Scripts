; ----------------------------------------------------------------------------
; rest (drivers) - the FATIGUE / REST aspect: a real physiological fatigue model
; drives when an NPC sleeps.
;
; A man knows his tiredness only as his {@self alertness <band>}, which run-physiology
; (funcs/physiology.mc) mints from his masked sleepiness.
;
; Three rules:
;   - sleep        : tired or sleepy -> go-to-bed (tasks/go-to-bed-task.mc), which goes home to
;                    a bedroom and SLEEPs there; a need while tired, a crisis once sleepy. A
;                    night's unslept debt tires him in the day, and that is a nap. A pain that
;                    would rouse him keeps him from sleep until it fades.
;   - sleep-where-he-is : the last means, with no door and no walk in it.
;   - idle-go-home : the mild fallback - when nothing pulls you, drift home.
; ----------------------------------------------------------------------------


(driver sleep-driver
  (belief {@self alertness tired|sleepy} {@self pain ?pain}
    (when (< ?pain k-rousing-pain))
    (role ?home {@self home ?home}
      (declare-utility (flip {@self alertness sleepy} crisis need) default)
      (effects (maintain-proposal {@self go-to-bed ?home})))))

; (no-bed-to-be-had ?sleepy) - @self has no home to sleep in, or has failed to get to it, or to a bed in it,
; since he grew sleepy (?sleepy).
(define-func (no-bed-to-be-had ?sleepy)
  (or (none {@self home ?})
      (any-happened-since (every {@self go-to-bed|enter-building (any {@self home ?}).target /fail /past}) ?sleepy)))

; The last means: a man all but asleep on his feet, with no bed to be had, sleeps where he is.
(driver sleep-where-he-is-driver
  (belief {@self alertness sleepy}:?sleepy {@self pain ?pain} (no-bed-to-be-had ?sleepy)
    (when (< ?pain k-rousing-pain))
    (declare-utility crisis fallback)
    (effects (maintain-proposal {@self SLEEP}))))

; the mild fallback: anywhere but home with nothing else eligible -> drift home.
(driver idle-go-home-driver
  (role ?home {@self home ?home}
              (not (spatial @self unit ?home))
    (declare-utility idle fallback)
    (effects (maintain-proposal {@self enter-building ?home}))))
