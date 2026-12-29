; ----------------------------------------------------------------------------
; look-idle (think) - a man @self holds busy is at nothing before his eyes: in sight, away from where he
; said the busy line, no act of his under way. It begins as @self sees him so, never earlier: a man just come
; into view was not watched before. Kept up, it frees him (thinks/look-free-think.mc).
; ----------------------------------------------------------------------------

(think look-idle
  (role ?man {?man busy ?}:?busy
    (belief (in-sight ?man)
            (not (same-place (spatial ?man space) (place-of ?busy.target)))
            (none {?man ? ? ? /act /pres}))
    (effects (maintain-belief {?man look-idle ?busy.target}))))
