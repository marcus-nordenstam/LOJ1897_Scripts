; ----------------------------------------------------------------------------
; create_entity ?kind - the one general act of bringing an entity of ?kind into
; being out of thin air, on the floor within reach of @self, or on a stair, where
; there is no such floor, anywhere on it (a document, a listing, a letter - any prop).
; Dumb: it only creates. What to do with the fresh entity (WRITE on it, ADDRESS it, STACK-PUT it, give it) is the task's job; the
; task binds the new entity by kind at @self afterwards.
;
; (apply-variation ?thing <name>) dresses a fresh entity as the named variation of its kind.
; ----------------------------------------------------------------------------

; ONE AT A TIME. Its whole point is to bring a NEW thing into being, so it is the one
; kind of act that must never be shared: two rungs minting {@self CREATE-ENTITY x}
; are asking for two things, and the proposal merge would give one of them nothing -
; its postlude never runs, so the key it meant to stash the fresh entity under stays
; empty and its stage waits for ever. Proposing a second one while another is live is
; an authoring error and says so out loud.
(action {@self CREATE-ENTITY ?kind}:?CREATE-ENTITY
  (motor body-motor)
  (flags one-at-a-time)
  (duration (seconds 5 min))
  (effects
    (find-spot ?kind /(on-floor-of (spatial @self space /env)) /(at-or-near @self) /(can-reach @self) /env): ?spot
    (create-entity ?kind (flip (is-spot ?spot) ?spot (spatial @self space /env))): ?made
    (observe ?made): ?known
    (bb-write ?CREATE-ENTITY bbk-created ?known)
    (set-outcome ?CREATE-ENTITY /succ)))
