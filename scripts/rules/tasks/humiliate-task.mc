; ----------------------------------------------------------------------------
; humiliate ?victim - a public put-down. @self tells the victim the slight to his face:
; the victim AND everyone in the room hear it through the real auditory channel, so the victim's own degrade construals fire off the PERCEIVED record
; (NO fiat cross-mind write, no principals-only incident anchor). The ended {@self
; humiliate ?victim} belief IS the deed memory; the crime row records it. A dead
; victim -> abandon.
;
; INTERIM content: the SAY carries the deed itself, {@self humiliate ?victim} (what the victim
; perceives and construes). The quoted barb-content ladder (the actual words) is the deferred
; follow-up that replaces this with a (tell-to) barb fact.
; ----------------------------------------------------------------------------

(task {@self humiliate ?victim}:?humiliate
  (belief-timeout 15 min)
  (obs)
  (tar [k human] @object)
  (construed-act degrade-act wrong-act)
  (facets gossip-worthy) (tell-rank 4)
  (and
    (try
      (role ?vhome {?victim home ?vhome}
        (when (and -{?victim condition [k dead]}
                   (not (spatial ?victim co-located @self))
                   (unknown (spatial ?victim space))))
        (effects (maintain-proposal {@self enter-building ?vhome}))))
    (try
      (when (and -{?victim condition [k dead]}
                 (or (spatial ?victim co-located @self) (spatial ?victim space))
                 -{@self SAY (msg {@self humiliate ?victim}) ?victim /succ /caused_by ?humiliate}))
      (declare-utility always-pick)
      (effects (maintain-intent
                 {@self intent {@self SAY (msg /utterable {@self humiliate ?victim}) ?victim}})))
    (try
      (belief {@self SAY (msg {@self humiliate ?victim}) ?victim /succ /caused_by ?humiliate}
        (effects
          (record-crime @self ?victim public-humiliation humiliate @u @u)
          (set-outcome ?humiliate /succ))))
    (try
      (role ?victim {?victim condition [k dead]}
        (effects (set-outcome ?humiliate /fail))))))
