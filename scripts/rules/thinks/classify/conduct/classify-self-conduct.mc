; ----------------------------------------------------------------------------
; Conduct bands (per-observer repute layer, SELF side). Bands @self's own conduct
; dimensions into {@self <dim> [k conduct-level ...]} beliefs so the per-observer
; repute fuse can read a uniform banded belief for @self AND for a tracked other.
; @self reads its OWN dims (honest self-image, no telepathy); the OTHER side
; (conduct_bands_others.mc) abduces {?other <dim> <level>} from what it witnessed.
;
; Four dims band here (honesty / diligence / generosity / sobriety); the fuse's
; remaining terms come from elsewhere - piety from {X piety} (classify-self-piety and
; classify-others-piety), decorum from the {X decorum} float, and chastity
; on demand from (count (every {X lover ? /ever})). Sobriety is his drinking alone
; (funcs/sobriety.mc), held down by a craving for drink. Bands: good >= 0.66, fair >= 0.33,
; lax the floor.
; ----------------------------------------------------------------------------

(think classify-self-conduct
  ; Monthly: sobriety and generosity read his act memories, which no single commit re-bands.
  (cooldown 1 m try-once)

  (belief {@self politeness ?politeness}
              {@self machiavellianism ?machiavellianism}
              {@self industriousness ?industriousness}
              {@self compassion ?compassion}
              {@self class-situation ?}

    (effects
      ; A standing craving for drink caps sobriety at 0.15.
      (prob {@self craving ?}): ?craving
      (bind (what-sobriety @self) ?sober)
      (mint-band {@self honesty}    (/ (+ ?politeness (- 1.0 ?machiavellianism)) 2.0)
        [k good] 0.66 [k fair] 0.33 [k lax] -1)
      (mint-band {@self diligence}  ?industriousness
        [k good] 0.66 [k fair] 0.33 [k lax] -1)
      (tolerate (+ (count (every {@self give ? /ever} (where (not (is-belief (caused-by @o {@self pay ? ? /ever}))))))
                   (count (every {@self GIVE-ALMS ? /succ /ever})))): ?gifts
      (mint-band {@self generosity} (clamp (+ ?compassion (* (>= ?gifts 1) 0.20)) 0.0 1.0)
        [k good] 0.66 [k fair] 0.33 [k lax] -1)
      (mint-band {@self sobriety}   (clamp (+ (* (- 1.0 ?craving) ?sober)
                                              (* ?craving (min ?sober 0.15))) 0.0 1.0)
        [k good] 0.66 [k fair] 0.33 [k lax] -1))))
