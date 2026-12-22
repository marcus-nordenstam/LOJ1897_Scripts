; ----------------------------------------------------------------------------
; borrowing-driver - once in a while an adult borrows from another adult he is acquainted with
; (RULED Marcus 2026-12-03: nobody is in debt to a man he does not know) and whose home he knows: he
; calls on him there (tasks/seek-loan-task.mc), never from his work: a man at his post does not leave it
; to call on anyone. One creditor at a time; the roll is latched, and TAKE-LOAN's {@self owe ?creditor}
; drops that creditor from the cast.
; ----------------------------------------------------------------------------

; A home of ?creditor's that go-to can take @self to.
(define-func has-reachable-home (?creditor)
  (bind @false ?found)
  (for-each ?home (every {?creditor home ?})
    (if (go-reachable ?home.target)
        (then (bind @true ?found)
              (break))))
  ?found)

(driver borrowing-driver
  (cooldown 1 m try-once)
  (rng-stream behaviour)
  (belief {@self industriousness ?industriousness}
              {@self isa human, condition alive}
              {@self age-band youth|young-adult|middle-aged|mature|elderly}
    (role ?creditor {?creditor isa human, condition alive}
                    {?creditor age-band youth|young-adult|middle-aged|mature|elderly}
                    {@self acquaintance ?creditor}
                    {?creditor home ?}
                    (has-reachable-home ?creditor)
                    -{@self owe ?creditor}
                    (select (policy first-match))
      (when (not (at-work)) (latch-eval (chance (* 0.005 (- 1.5 ?industriousness)))))
      (declare-utility errand)
      (effects (maintain-proposal {@self seek-loan ?creditor})))))
