; ----------------------------------------------------------------------------
; pub-crowded (reflex) - he sees a bar-room crowded, and has no drink there yet: for
; k-crowd-put-off-hours he wants no drink out (bbk-pub-crowded, boards/errands.mc, which the drivers of
; go-drink read), whatever the room does meanwhile, and then he may try again. A man with his drink stays
; (drinking, tasks/go-drink-task.mc), and one in another bar-room minds only his own.
; ----------------------------------------------------------------------------

(define-const k-crowd-put-off-hours 1)

(reflex {?room crowded 1}
  (belief (is-a ?room bar-room)
          (or (not (stands-in-room bar-room)) (eq (spatial @self space) ?room))
          (not (drinking)))
  (effects (bb-maintain @self bbk-pub-crowded ?room (seconds k-crowd-put-off-hours h))))
