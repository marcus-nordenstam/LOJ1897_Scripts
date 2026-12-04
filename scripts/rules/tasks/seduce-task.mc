; ----------------------------------------------------------------------------
; seduce ?paramour - take a new lover to replace a lost attachment. @self reaches the
; paramour and, discreetly (no spouse in the room) and only if opposite-sex and non-kin,
; proposes the SHARED consummation act HAVE-SEX-WITH (reused, never duplicated). The sex
; record then lets recognize-lover recognise the `lover` bond on both sides (no fiat mint),
; and THAT recognition is the seduce's conclusive outcome. A dead, same-sex, or kin
; paramour cannot be seduced -> abandon. Already a lover -> the deed is already done.
; ----------------------------------------------------------------------------

(task {@self seduce ?paramour}:?seduce
  (belief-timeout 2 h)
  (flags news-worthy) (facets gossip-worthy) (tell-rank 5)
  (track-skill-level [k seduction])
  (tar [k human] @object)
  (construed-act intimacy-act)
  (facets blackmailable)
  (and
    (try
      (when (and -{?paramour condition [k dead]}
                 -{@self lover ?paramour}
                 (not (near-enough [k reach] ?paramour))
                 (spatial ?paramour space)))
      (effects (maintain-proposal {@self go-to ?paramour [k reach]})))
    (try
      (role ?phome {?paramour home ?phome}
                   -{@self lover ?paramour}
        (when (and -{?paramour condition [k dead]}
                   (not (near-enough [k reach] ?paramour))
                   (unknown (spatial ?paramour space))))
        (effects (maintain-proposal {@self enter-building ?phome}))))
    (try
      (role -?spouse [k human] {@self spouse ?spouse} (spatial ?spouse co-located @self))
      (belief {@self gender ?gender}
                  -{@self lover ?paramour}
                  -{@self (labels-under [k kin-group]) ?paramour}
                  -{@self HAVE-SEX-WITH ?paramour /succ /caused_by ?seduce}
                  (near-enough [k reach] ?paramour)
        (when (and -{?paramour condition [k dead]}
                   -{?paramour gender ?gender}))
        (declare-utility always-pick)
        (effects (maintain-proposal {@self HAVE-SEX-WITH ?paramour}))))
    (try
      (belief {@self lover ?paramour}
        (effects (set-outcome ?seduce /succ))))
    (try
      (belief {@self gender ?gender}
        (when (or {?paramour condition [k dead]}
                  {?paramour gender ?gender}
                  {@self (labels-under [k kin-group]) ?paramour}))
        (effects (set-outcome ?seduce /fail))))))
