; ----------------------------------------------------------------------------
; pace - how hard a man pushes on his way. Whoever reads the motivation declares how pressing it is
; ((declare-urgency ..), the band's twin), and every act under it carries that; the mover that
; proposes his walk - go-to, cross, enter-room - reads its own (urgency ..) and has him hurry when it
; is pressing enough: he runs, unless his body will not let him, and then he walks as fast as he can.
; How fast that is, is his body's (body-pace, looks.mc) - the push is only how hard he drives it.
; ----------------------------------------------------------------------------

; How pressing an act must be before the man doing it hurries.
(define-const k-hurry-urgency 3.0)

; How hard a hurried man pushes: a run at a jog, not a sprint; a walk as fast as a man can walk.
(define-const k-hurried-run-push 0.7)

(define-const k-hurried-walk-push 1.35)

; (hurried ?act) - @self's ?act is pressing enough that he hurries on his way to it.
(define-func hurried (?act)
  (>= (urgency ?act) k-hurry-urgency))

; (at-least ?value ?floor) - ?value is something, and no less than ?floor.
(define-func at-least (?value ?floor)
  (cond (case (unsubstantial ?value) @false)
        (else (>= ?value ?floor))))

; (can-run) - @self feels nothing in himself that stops him running: no lame leg, not old, not
; staggering drunk - what gives his body a gait other than steady (body-gait, looks.mc).
(define-func can-run ()
  (not (or (at-least (pick (any /most-substantial {@self lameness ?lameness}) /(substantial-pick ?lameness)) k-limping-lameness)
           (at-least (pick (any /most-substantial {@self age ?age}) /(substantial-pick ?age)) (from-age elderly))
           (at-least (pick (any /most-substantial {@self intoxication ?intoxication}) /(substantial-pick ?intoxication)) k-staggering-intoxication))))

; (runs-to ?act) - @self runs on his way to ?act: it is pressing, and he can.
(define-func runs-to (?act)
  (and (hurried ?act) (can-run)))
