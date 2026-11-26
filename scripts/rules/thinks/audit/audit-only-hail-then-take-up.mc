; talk-invariant I3 - the only way into a talk is a hail and its take-up: a man holds his part in a talk
; only by taking a hail up, or by his own hail being taken up.

; (joined-by-hail ?talk) - @self's part in ?talk was begun by a take-up or a hail of his.
(define-func joined-by-hail (?talk)
  (bind (any {?talk participant @self}) ?part)
  (and (is-belief ?part)
       (or (substantial (caused-by ?part {@self take-up ? /ever}))
           (substantial (caused-by ?part {@self hail ? /ever})))))

(audit audit-only-hail-then-take-up
  (role ?talk (bb-public-every ?talk bbk-roster @self)
    (when (and (holds-part @self ?talk) (not (joined-by-hail ?talk))))
    (effects
      (debug-print "talk-invariant I3 ONLY-HAIL-THEN-TAKE-UP: @self holds his part in ?talk, begun by no take-up or hail of his")
      (expect @false "talk-invariant I3 ONLY-HAIL-THEN-TAKE-UP: a man is in a talk he entered by no hail and take-up"))))
