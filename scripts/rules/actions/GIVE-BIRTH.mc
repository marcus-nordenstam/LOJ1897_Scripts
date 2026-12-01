; ----------------------------------------------------------------------------
; give-birth (action) - the physical act of delivery: a woman carrying a
; pregnancy bears the child of herself and the man her body is pregnant by, in
; the room she is standing in. The THIRD way a human comes into being, beside the founder pass and the
; immigrant arrival, and the only one with a lineage - so it seeds the SAME
; genetic layer those do (human-traits.mc), with both parents supplied instead of
; neither. That is the whole difference between being born and being minted.
;
; The father is read off her body (pregnant-by), never handed in by her mind: a
; body bears its child whoever she takes the father to be, or if she has no idea.
;
; PHYSICAL ONLY. A newborn gets a body, its parents' traits, the knowledge of
; who bore it and her home, ?home, which the give-birth task hands in: the child
; lives where its mother does, and takes her home and household (take-home). It
; gets no name - CHRISTEN gives it - and no nationality or class: those are
; beliefs, and an action may not read beliefs (action-purity).
; The mother's own beliefs about the child - her bond, the end of her pregnancy -
; are the give-birth task's (tasks/give-birth-task.mc), which reads the child off
; this act's `created`.
;
; Who ELSE learns of the child is not settled here either. The newborn knows the
; mother it sees bear it; she introduces it to its father and to her other
; children; every other relative learns the ordinary way, by meeting it or being
; told. The newborn's mind is seeded the way world-gen seeds a founder's -
; (enter-mind ?baby), the one seam that writes a mind other than the actor's -
; before it has ever deliberated.
;
; Delivering ENDS the pregnancy's physiology - pregnant-when / pregnant-by.
; ----------------------------------------------------------------------------

(include "../../funcs/human-traits.mc")
(include "../../funcs/age.mc")
(include "../../funcs/money.mc")

(action {@self GIVE-BIRTH ?home}:?GIVE-BIRTH
  (motor all)
  (xaction ?xgive-birth)
  (presentation
    (preroll 0.0) (in 0.5) (out 0.5))
  (duration (seconds k-birth-labour-minutes min))
  (effects
    ; Born where the mother is. A woman with no room under her cannot deliver -
    ; there would be nowhere to put the child. It lies on the free standing spot
    ; nearest her in her room, else in another room of the home it is born in
    ; (stand-room); a home with no spot free in any room is an authoring error.
    (spatial @self space /env): ?room
    (check (substantial ?room))
    (attr @self pregnant-by): ?father
    (table-sample-weighted gender_dist value weight): ?gender
    (stand-room (spatial ?room unit /env) ?room): ?born-in
    (check (substantial ?born-in))
    (create-entity [k human] (find-spot [k human] [/on_floor_of ?born-in] [/near @self] /env)): ?baby
    (check (substantial ?baby))
    (set-attr ?baby gender ?gender)
    (set-attr ?baby game-role [k nonplayer])
    (seed-human-genetics ?baby ?gender @self ?father)
    (seed-handwriting ?baby @nothing @self)
    (seed-npc-habits ?baby)
    (set-attr ?baby parentless 0)
    (set-attr ?baby birth-date (create-date (time year) (time month) (time day)))
    (start-aging ?baby)
    (seed-carrying-cash-pile ?baby)
    (seed-human-vitals ?baby)
    ; The mother is read off the act's abs twin: inside the baby's mind her own
    ; symbols name nothing.
    (enter-mind ?baby)
    (observe ?xgive-birth.subject): ?known-mother
    (begin-belief {@self mother ?known-mother})
    (observe ?xgive-birth.target): ?known-home
    (take-home ?known-home child)
    (exit-mind)
    ; She sees the child she bore, and the give-birth task takes it from there.
    (observe ?baby): ?known-baby
    (bb-write ?GIVE-BIRTH created ?known-baby)
    (set-attr @self pregnant-when @unassigned)
    (set-attr @self pregnant-by @unassigned)
    (set-outcome ?GIVE-BIRTH /succ)))

; How long a delivery occupies the mother.
(define-const k-birth-labour-minutes 240)
