; ----------------------------------------------------------------------------
; humanize-player - everything make-human does to a human EXCEPT mint it.
;
; The player's env entity is minted by the ENGINE, not here: only make_entity can
; route an entity into the player population, and that population choice cannot be
; changed afterwards. So the layer that turns that bare entity into a PERSON - sex,
; age, name, the genetic profile every NPC reads off him - is called on it after the
; fact, with the gender the player's own .gr-spawn already fixed by choosing his body.
;
; No self-beliefs: seed-human-self-beliefs enters the subject's mind, and the player
; is not sentient - he carries no mind to hold them. What he needs is the PERCEIVABLE
; layer, which is exactly the attrs below.
;
; ?female is a 0/1 flag, not a kind: the engine knows only which body the player's
; .gr-spawn picked, and every world term the answer implies - the gender kinds, the class
; he is taken for - is named HERE, where world terms belong.
; ----------------------------------------------------------------------------

(include "make-person.mc")

(define-func humanize-player (?p ?female)
  (check ?p)
  (if ?p
    (then
      (make-person ?p (flip (= ?female 1) female male) middle
                   (table-sample-weighted nationality-dist value weight) @nothing)
      (set-attr ?p game-role player)
      ?p)))
