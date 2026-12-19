; ----------------------------------------------------------------------------
; hands.mc - the grip edge, written ONCE.
;
; A thing is held by a HAND and let go AT A PLACE, and both of those are writes on
; the spatial index - the same two writes at either LOD, because two hands is two
; things carried whoever is watching (action_unification_plan.md 5.2 finding 3).
; GRASP and STACK-TAKE take; UNGRASP and PUT release. The PICTURE of it - the socket
; the thing hangs on, the transform it comes to rest at - is the presentation wall's
; and lives in funcs/presentation.mc.
;
; These are the funcs the isim handlers' env-writing halves were going to make in
; mx_* calls, and the reason there is nothing new underneath them: the hsim bodies
; were already on the spatial index, so the port is a re-homing rather than a
; rewrite (5.6).
; ----------------------------------------------------------------------------

; The hand closes: the grip edge points at ?hand, and @self sees what he is holding.
; (observe ..) is what makes the grip a fact in his own mind and not only in the
; world - a man knows what is in his hand.
(define-func grip-into-hand (?item ?hand)
  (spatial-write ?item gripped-by ?hand /env)
  (observe ?item))

; The hand opens: the grip edge is cleared and the thing is on ?dest, the spot its proposer
; chose; relocate files the thing in the space it lands in. BOTH writes
; are needed: clearing the grip without setting the thing down leaves it held by nothing
; and standing nowhere.
(define-func release-grip (?item ?dest)
  (spatial-write ?item gripped-by @nothing /env)
  (relocate ?item ?dest)
  (observe ?item))

; (stow-new ?who ?kind) - a new ?kind stowed about ?who: made where he stands, gripped by the man himself,
; not a hand, and out of sight; the thing.
(define-func stow-new (?who ?kind)
  (create-entity ?kind (spatial ?who bounds /env)): ?stowed
  (spatial-write ?stowed gripped-by ?who /env)
  (set-hidden ?stowed @true)
  ?stowed)

; The hand @self has free, the right before the left; @nothing with both full.
(define-func free-hand ()
  (bind (spatial @self right-hand) ?right)
  (bind (spatial @self left-hand) ?left)
  (cond (case (empty (tolerate (spatial ?right grip))) ?right)
        (case (empty (tolerate (spatial ?left grip))) ?left)
        (else @nothing)))

; Where a thing released from ?hand comes to rest: the free spot where the whole thing fits,
; on the surface under the hand, nearest it. @fail while no spot there is free, which the
; caller treats as "not yet".
(define-func hand-rest-spot (?hand ?item)
  (find-spot ?item /(at-or-near ?hand)))

; Whatever ?hand grips it lets go of, set down where it can rest under the hand.
(define-func release-hand (?hand)
  (for-each ?item (spatial ?hand grip /env)
    (release-grip ?item (hand-rest-spot ?hand ?item))))

; Both of ?who's hands open. The engine calls it when a scripted Editor take is cut.
(define-func /release-hands release-hands (?who)
  (release-hand (spatial ?who left-hand /env))
  (release-hand (spatial ?who right-hand /env)))
