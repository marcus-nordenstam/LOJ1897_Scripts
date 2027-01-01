; ----------------------------------------------------------------------------
; cross ?passage - step up to it, open it if it is shut, and step through into whatever lies
; beyond: a man goes through a door to find out what is on the other side, and seeing the space he
; steps into is how he learns it. The one block that touches a passage: nothing else proposes OPEN
; on one. He stands in the room on his side of it when it begins - getting there is his go-to's -
; so every stance it seeks is in the room he is in. A (sequence ..): every stage tests the world
; in its effects, so a man already at the door, or a door already open, falls through to the next
; stage. While the passage is shut he goes to a stance within reach of it. With every stance by it
; taken, or no free floor beyond it, he waits his turn, k-doorway-minutes of it; a shut one that nobody
; could stand at to open, crowd or no crowd, fails it at once. The step through ends when he is in
; the space beyond, and the cross with it. A passage he believes locked, a turn that never comes, an
; OPEN that fails, or a walk he cannot make fails the cross, and the go-to that proposed it tries
; another way.
; ----------------------------------------------------------------------------

(task {@self cross ?passage}:?cross
  (belief-timeout 5 min)
  (tar @excl ^portal)
  (init (check (in-near-room ?passage)))
  (and
    (sequence
      (stage (wait-on ?passage cross k-doorway-minutes min)
             (bind ?before (flip (barred ?passage) (claim (passage-stance ?passage)) @nothing))
             (effects (if (and (is-spot ?before) (not (stands on-spot ?before)))
                          (then (maintain-proposal {@self go-to ?before on-spot})))))
      (stage (belief (or (not (barred ?passage)) (spatial @self can-reach ?passage /env)))
             (effects (if (barred ?passage)
                          (then (maintain-proposal {@self OPEN ?passage})))))
      (stage (wait-on ?passage cross k-doorway-minutes min)
             (bind ?beyond (claim (passage-spot-beyond ?passage)))
             (effects (if (runs-to ?cross)
                          (then (maintain-proposal {@self RUN ?beyond in-space}))
                          (else (maintain-proposal {@self WALK ?beyond in-space}))))))
    (try (belief (barred ?passage) (not (passage-stance-exists ?passage)))
         (effects (set-outcome ?cross /fail)))
    (try (belief (barred-locked ?passage))
         (effects (note-hindrance ?cross ?passage locked) (set-outcome ?cross /fail)))
    (try (belief (not (barred-locked ?passage))
                 (or {@self OPEN ?passage /fail /(caused-by ?cross)}
                         {@self go-to|WALK|RUN ? /fail /(caused-by ?cross)})
           (effects (set-outcome ?cross /fail))))))

; How long he waits his turn at a doorway others are going through or stand before.
(define-const k-doorway-minutes 4)

; The free floor spot through ?passage from where @self stands, whether or not he knows the
; space there: in a room the free spot nearest its middle, clear of the way for whoever comes
; through after him; out of doors at least k_passage_clear_out_m out from the doorway, further out or
; to either side when that is taken. A search: the rung that stands him there claims it.
(define-func (passage-spot-beyond ?passage)
  (find-spot @self /(beyond ?passage) /(near ?passage) /(at-or-near @self)))

; The free stance on @self's side of ?passage from which he can reach it, to work it. @fail
; while every such stance is taken. A search: the rung that stands him there claims it.
(define-func (passage-stance ?passage)
  (find-spot @self /(before ?passage) /(near ?passage) /(at-or-near @self)
                       /(can-reach ?passage)))

; There is a stance on @self's side of ?passage from which he can reach it, though others may hold
; every one.
(define-func (passage-stance-exists ?passage)
  (is-spot (find-spot @self /(before ?passage) /(near ?passage) /(at-or-near @self)
                      /(can-reach ?passage) /unclaimed)))

; ?barrier bars the way as @self believes it: shut and unbroken. @nothing bars nothing.
(define-func (barred ?barrier)
  (and (substantial ?barrier)
       (substantial (any {?barrier opening-status shut}))
       (unsubstantial (any {?barrier integrity broken}))))

; ?barrier bars the way and @self believes it locked: opening it will not do.
(define-func (barred-locked ?barrier)
  (and (barred ?barrier)
       (substantial (any {?barrier lock-status locked}))))
