; ----------------------------------------------------------------------------
; humanize-player - everything make-human does to a human EXCEPT mint it.
;
; The player's env entity is minted by the ENGINE, not here: only make_entity can
; route an entity into the player population, and that population choice cannot be
; changed afterwards. So the layer that turns that bare entity into a PERSON - sex,
; age, name, the genetic profile every NPC reads off him - is called on it after the
; fact, with the character table that says who he is, @nothing for a man like any other.
;
; No self-beliefs: seed-human-self-beliefs enters the subject's mind, and the player
; is not sentient - he carries no mind to hold them. What he needs is the PERCEIVABLE
; layer, which is exactly the attrs below.
; ----------------------------------------------------------------------------

(include "make-person.mc")

(define-func (humanize-player ?p ?character)
  (check ?p)
  (if ?p
    (then
      (given ?character class-situation middle): ?class
      (given ?character nationality (table-sample-weighted nationality-dist value weight)): ?nationality
      (make-person ?p (given ?character gender male) ?class ?nationality ?character)
      (set-attr ?p own-class ?class)
      (set-attr ?p own-nationality ?nationality)
      (set-attr ?p game-role player)
      ?p)))
