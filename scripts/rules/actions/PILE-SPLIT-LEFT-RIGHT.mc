; ----------------------------------------------------------------------------
; PILE-SPLIT-LEFT / PILE-SPLIT-RIGHT ?from ?count - count ?count units off a pile within reach
; into a new pile of the same content, held in the left / right hand. ?count may be 0: an
; empty pile to start one with.
; ----------------------------------------------------------------------------

(action {@self PILE-SPLIT-LEFT ?from ?count}:?PILE-SPLIT-LEFT
  (motor left-hand-motor)
  (duration (seconds 1 min))
  (effects
    (split-pile-into-hand ?from ?count (spatial @self left-hand /env))
    (set-outcome ?PILE-SPLIT-LEFT /succ)))

(action {@self PILE-SPLIT-RIGHT ?from ?count}:?PILE-SPLIT-RIGHT
  (motor right-hand-motor)
  (duration (seconds 1 min))
  (effects
    (split-pile-into-hand ?from ?count (spatial @self right-hand /env))
    (set-outcome ?PILE-SPLIT-RIGHT /succ)))

; (split-pile-into-hand ?from ?count ?hand): count ?count units off ?from, within @self's
; reach, into a new pile of the same content gripped in ?hand, which must be empty. Returns the
; new pile as @self knows it.
(define-func split-pile-into-hand (?from ?count ?hand)
  (check (spatial @self can-reach ?from /env))
  (check (empty (spatial ?hand grip /env)))
  (check (>= (attr ?from count) ?count))
  (create-entity [k pile] (spatial @self space /env)): ?split
  (set-attr ?split content-kind (attr ?from content-kind))
  (set-attr ?split count 0)
  (pile-add ?from (- 0 ?count))
  (pile-add ?split ?count)
  (grip-into-hand ?split ?hand))
