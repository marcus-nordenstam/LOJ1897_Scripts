; ----------------------------------------------------------------------------
; life-aim (classifier, Shape M). The dominant of the seven aims - an argmax over
; multiplicative composites; the floor keeps a featureless NPC wanting to belong
; somewhere. (mint-argmax) ends the prior dominant on a qualitative shift and marks
; both ends core-episode so the multi-decade interval history survives semantic
; compression.
;
; Reads devoutness, rootedness, the wealth/decorum floats via (any ..).target, the situation bands
; + (present ...) via (believes ...), whether he remembers ever worshipping (any {@self WORSHIP
; /ever}), and the friends apart from his spouse and his kin, each once. Gated on wealth, decorum and
; the social trajectory being derived, and taken afresh each month.
; ----------------------------------------------------------------------------

(think classify-life-aim
  (cooldown 1 m try-once)
  (cease-after-fire)
  (rng-stream behaviour)

  (belief {@self compassion ?compassion}
              {@self politeness ?politeness}
              {@self industriousness ?industriousness}
              {@self assertiveness ?assertiveness}
              {@self machiavellianism ?machiavellianism}
              {@self narcissism ?narcissism}
              {@self enthusiasm ?enthusiasm}
              {@self devoutness ?devoutness}
              {@self rootedness ?rootedness}
              {@self wealth ?wealth}
              {@self decorum ?decorum}
              {@self social-trajectory ?}

    (effects
      (mint-argmax {@self life-aim} 0.01 [k belonging-aim]
        [k legacy-aim]
          (* (/ (+ ?compassion ?politeness) 2.0)
             (+ 0.3 (* (prob {@self child ?}) 0.7))
             (+ 0.3 (* (clamp (+ (prob {@self class-situation [k upper]})
                                 (prob {@self class-situation [k middle]})) 0.0 1.0) 0.7)))
        [k wealth-aim]
          (* ?industriousness
             (- 1.0 ?devoutness)
             (max (- 1.0 ?wealth)
                  (prob {@self social-trajectory [k rising]})))
        [k piety-aim]
          (* ?devoutness
             (- 1.0 (clamp (+ 0.05
                              (* (+ (count (every {@self (theme-labels violent-to) ? /ever} [/limit k-piety-crimes-weighed]) /float)
                                    (count (every {@self steal ? /ever} [/limit k-piety-crimes-weighed]) /float)) 0.25)) 0.0 1.0))
             (flip (substantial (any {@self WORSHIP /ever})) 1.0 0.4))
        [k respectability-aim]
          (* ?politeness
             ?devoutness
             (+ 0.2 (* (prob {@self class-situation [k middle]}) 0.8))
             ?decorum)
        [k autonomy-aim]
          (* ?assertiveness (- 1.0 ?rootedness))
        [k power-aim]
          (* ?machiavellianism
             ?narcissism
             (+ 0.3 (* (>= (prob {@self job.salary ?}) 1.0) 0.7)))
        [k belonging-aim]
          (* ?enthusiasm
             (- 1.0 ?rootedness)
             (clamp (* (+ (count-friends-apart) (count-close-friends-apart)) 0.2) 0.0 1.0))))))
