; ----------------------------------------------------------------------------
; (articulate ?thing ?amount ?who) - ?who moves an articulated part to ?amount in 0..1 of open: a
; door swings away from ?who about its hinge-side edge, as far as its swing-angle, and back the way
; it opened; a window and a cabinet-door swing through their swing-angle as signed, a drawer and a
; sliding-door slide through drawer-travel of their depth. Writes open-amount and the pose and nothing else: the act
; that moves the part writes its opening-status when it concludes. Called from the effects of
; OPEN, CLOSE and FORCE-ENTRY.
; ----------------------------------------------------------------------------

; A double-door holds still as its passage's throat while its door-leaf parts swing, each by its
; own hinge-side and swing-angle.
(define-func (articulate ?thing ?amount ?who)
  (cond (case (or (is-a ?thing drawer) (is-a ?thing sliding-door))
              (slide ?thing ?amount (attr ?thing drawer-travel)))
        (case (is-a ?thing double-door)
              (for-each ?leaf (spatial ?thing parts door-leaf /env)
                (swing ?leaf ?amount (attr ?leaf hinge-side) (attr ?leaf swing-angle) ?who)))
        (case (is-a ?thing door)
              (swing ?thing ?amount (attr ?thing hinge-side) (attr ?thing swing-angle) ?who))
        (else (swing ?thing ?amount (attr ?thing hinge-side) (attr ?thing swing-angle))))
  (set-attr ?thing open-amount ?amount))
