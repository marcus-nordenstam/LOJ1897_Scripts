; ----------------------------------------------------------------------------
; denounce ?innocent ?victim - a letter to the police naming ?innocent as ?victim's
; killer, signed with a made-up name. The alias is invented once (INVENT-ALIAS) and kept
; on the task, so every step writes the same letter; the hand is the writer's own, which
; WRITE stamps on it whatever name it is signed with.
; ----------------------------------------------------------------------------

(task {@self denounce ?innocent ?victim}:?denounce
  (belief-timeout 30 min)
  (tar [k human] @object)
  (aux [k human] @object)
  (role ?my-home {@self home ?my-home}
    ; Ordered: a posted letter ends it, a dead innocent voids it, and a letter in hand is
    ; finished before another is made.
    (stable-or
      (try
        (belief {@self send-mail ? ? /succ /caused_by ?denounce}
          (effects
            (bb-clear ?denounce bbk-alias)
            (set-outcome ?denounce /succ))))
      (try
        (role ?innocent {?innocent condition [k dead]}
          (effects
            (bb-clear ?denounce bbk-alias)
            (set-outcome ?denounce /fail))))
      (try
        (role ?ltr [k forged-letter] (spatial @self can-reach ?ltr /env)
                                     {@self WRITE ?ltr ? /succ}
                                     -{@self send-mail ?ltr ? /succ}
          (role ?out [k outgoing-mail-stack] (within-place ?out ?my-home)
            (effects
              (check (substantial (attr ?ltr writing)))
              (check (substantial (attr ?ltr destination)))
              (maintain-proposal {@self send-mail ?ltr ?out})))))
      (try
        (role ?ltr [k forged-letter] (spatial @self can-reach ?ltr /env)
                                     (unsubstantial (attr ?ltr writing))
          (when (not (bb-any ?denounce bbk-alias)))
          (effects
            (maintain-proposal {@self INVENT-ALIAS [k middle]}:?INVENT-ALIAS
              [/postlude (bb-write ?denounce bbk-alias (bb-read ?INVENT-ALIAS bbk-alias))]))))
      (try
        (role ?ltr [k forged-letter] (spatial @self can-reach ?ltr /env)
                                     (unsubstantial (attr ?ltr writing))
          (role ?station [k police-station] {?station address ?station-address}
            (select (policy first-match))
            (when (bb-any ?denounce bbk-alias))
            (effects
              (maintain-proposal
                {@self write-doc ?ltr
                       (set-msg-rider
                         (set-msg-rider (nl-written-msg "?innocent killed ?victim")
                                        address ?station-address)
                         author (bb-read ?denounce bbk-alias))})))))
      (try
        (effects (maintain-proposal {@self CREATE-ENTITY [k forged-letter]}))))))
