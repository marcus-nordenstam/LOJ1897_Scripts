; ----------------------------------------------------------------------------
; carry-home ?ware ?dest - carry the ware he holds to ?dest and set it down at a free spot
; there (BRING).
; ----------------------------------------------------------------------------

(task {@self carry-home ?ware ?dest}:?carry-home
  (exclusive-group pursuit)
  (belief-timeout 1 h)
  (tar ?)
  (aux ?)
  (and
    (try
      (belief (not (spatial @self space ?dest))
        (effects (maintain-proposal {@self enter-room ?dest}))))
    (try
      (belief (spatial @self space ?dest)
        (when (poll (claim (rest-spot ?dest (held-ware @self ?ware)) (held-ware @self ?ware)): ?spot))
        (effects (maintain-proposal {@self BRING ?ware ?spot}))))
    (try
      (belief (spatial @self space ?dest)
        (when (poll (not (claim (rest-spot ?dest (held-ware @self ?ware)) (held-ware @self ?ware)))))
        (effects (set-outcome ?carry-home /fail))))
    (try
      (belief {@self BRING ?ware ? /succ /caused_by ?carry-home}
        (effects (set-outcome ?carry-home /succ))))))

; (held-ware ?who ?ware): a thing ?who BELIEVES it holds that is ?ware - an instance of
; the kind, or a pile whose content is the kind - or @nothing. What he has stowed is held
; too, so a ware is never matched by the pile kind alone.
(define-func held-ware (?who ?ware)
  (bind @nothing ?held)
  (for-each ?cand (spatial ?who hold)
    (if (or (is-a ?cand ?ware)
            (and (is-a ?cand [k pile]) {?cand content-kind ?ware}))
        (then (bind ?cand ?held)
              (break))))
  ?held)
