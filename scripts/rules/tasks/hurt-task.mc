; ----------------------------------------------------------------------------
; hurt (task) - a NON-LETHAL beating. Displaced rage (displace_kill) re-routes an
; unreachable kill onto a weaker innocent as a hurt; hurt reaches the victim and PUNCHes
; them senseless (knockout), never kills. Like the killing tasks, hurt is the actor's
; plan - the PUNCH blows are the (obs) witnessed violent acts that carry the blame, and
; because a beater's PUNCH traces (/caused_by) to no assault on THEM, appraisal keeps its
; wrong-act (the beater is blamed), whereas a defender's identical PUNCH is exonerated.
; The crime is recorded once the victim is beaten down.
; ----------------------------------------------------------------------------


(include "../../funcs/combat.mc")

(task {@self hurt ?victim}:?hurt
  (exclusive-group pursuit)
  (belief-timeout 10 min)
  (obs)
  (tar [k human] @object)
  (and
    ; REACH: route to the victim's known location, else their home.
    (try
      (when (and (not (near-enough [k reach] ?victim))
                 -{?victim awareness [k unconscious]}
                 (spatial ?victim space)))
      (effects (maintain-proposal {@self go-to ?victim [k reach]})))
    (try
      (role ?vhome {?victim home ?vhome}
        (when (and (not (near-enough [k reach] ?victim))
                   -{?victim awareness [k unconscious]}
                   (unknown (spatial ?victim space))))
        (effects (maintain-proposal {@self enter-building ?vhome}))))

    ; THE BEATING: PUNCH a conscious victim within reach.
    (try
      (when (and (near-enough [k reach] ?victim)
                 -{?victim condition [k dead]}
                 -{?victim awareness [k unconscious]}))
      (declare-utility always-pick)
      (effects (maintain-proposal {@self PUNCH ?victim})))

    ; CONCLUDE: the victim is beaten senseless (or already down) - record the assault
    ; (method PUNCH, goal hurt) and end the episode.
    (try
      (when (beaten-down ?victim))
      (effects
        (record-crime @self ?victim punch hurt @u @u)
        (set-outcome ?hurt /succ)))))

; ?man is beaten down as the deliberator knows him: senseless or dead.
(define-func beaten-down (?man)
  (or (substantial (any {?man awareness [k unconscious]}))
      (substantial (any {?man condition [k dead]}))))
