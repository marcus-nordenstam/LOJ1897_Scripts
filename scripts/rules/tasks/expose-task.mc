; ----------------------------------------------------------------------------
; expose ?victim - denounce the victim's non-spousal liaison publicly. @self tells the
; victim the secret to his face (the room hears {?victim lover ?partner} through the real
; auditory channel), then publish-secret-about seeds
; the victim's circle and the scandal spreads town-wide. The ended {@self expose ?victim}
; belief IS the deed memory; the crime row records it. Nothing to expose
; (no known liaison) or a dead victim -> abandon.
;
; DEFERRED: the anonymous_letter sibling method (a covert posted denunciation) - the
; confront (spoken) method is the migration; the letter method + the quoted barb content
; land later. publish-secret-about is a legitimate gossip cascade, not a fiat write.
; ----------------------------------------------------------------------------

(task {@self expose ?victim}:?expose
  (exclusive-group pursuit)
  (belief-timeout 30 min)
  (flags news-worthy) (facets gossip-worthy) (tell-rank 6)
  (tar @pattern)
  (construed-act expose-act betray-act wrong-act) (contradicts privacy)
  (and
    (try
      (belief -{@self spouse ?victim}
        (role ?partner {?victim lover|HAVE-SEX-WITH ?partner /ever}
                       -{?victim spouse ?partner /ever}
                       -{@self spouse ?partner}
                       (select (policy first-match))
          (role ?vhome {?victim home ?vhome}
            (when (and (not (spatial ?victim co-located @self))
                       (unknown (spatial ?victim space))))
            (effects (maintain-proposal {@self enter-building ?vhome}))))))
    (try
      (belief -{@self spouse ?victim}
                  -{@self SAY (msg {?victim lover ?}) ?victim /succ /caused_by ?expose}
        (role ?partner {?victim lover|HAVE-SEX-WITH ?partner /ever}
                       -{?victim spouse ?partner /ever}
                       -{@self spouse ?partner}
                       (select (policy first-match))
          (when (or (spatial ?victim co-located @self) (spatial ?victim space)))
          (declare-utility always-pick)
          (effects (maintain-intent {@self intent {@self SAY (msg /utterable {?victim lover ?partner}) ?victim}})))))
    (try
      (belief {@self SAY (msg {?victim lover ?}) ?victim /succ /caused_by ?expose}
        (effects
          ; TELEPATHY - this pushed the secret into every other mind. The SAY above is
          ; already the honest channel; the spread belongs to the hearers' own adoption.
          ; Commented out pending that redesign.
          ; (publish-secret-about @self ?victim)
          (record-crime @self ?victim confront-publicly expose @u @u)
          (set-outcome ?expose /succ))))
    (try
      (when (or (not (and -{@self spouse ?victim}
                          {?victim lover|HAVE-SEX-WITH ?partner /ever}
                          -{?victim spouse ?partner /ever}
                          -{@self spouse ?partner}))
                (not (alive ?victim))))
      (effects (set-outcome ?expose /fail)))))
