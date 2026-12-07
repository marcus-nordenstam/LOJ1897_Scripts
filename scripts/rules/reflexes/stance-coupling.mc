; ----------------------------------------------------------------------------
; stance-coupling (reflex, derive phase) - the durable relational residue of a feeling.
;
; A feeling toward a person, when it is NEW (a fresh emotion belief, or new information
; merged into one - a re-mint that brings a new cause), is felt on @self's stance toward
; that person. An edit that only re-stamps or decays the feeling is felt as nothing.
; A band it crosses into is caused by the feeling itself. No feeling moves trust: trust is whether
; he keeps faith, moved only by faith kept or broken (a betrayal, terms judged, his conduct).
; ----------------------------------------------------------------------------

(reflex {@self emotion [k anger] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] -0.4 ?emotion)
    (feel-stance ?focus [k esteem] -0.1 ?emotion)))

(reflex {@self emotion [k contempt] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] -0.2 ?emotion)
    (feel-stance ?focus [k esteem] -0.5 ?emotion)))

(reflex {@self emotion [k disgust] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] -0.3 ?emotion)
    (feel-stance ?focus [k esteem] -0.4 ?emotion)))

(reflex {@self emotion [k envy] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k esteem] -0.3 ?emotion)))

(reflex {@self emotion [k jealousy] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] -0.3 ?emotion)))

(reflex {@self emotion [k fear] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] -0.2 ?emotion)
    (feel-stance ?focus [k dread] 0.6 ?emotion)))

; Anxiety is the dread of what may come from him: a quarter of fear's.
(reflex {@self emotion [k anxiety] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k dread] 0.15 ?emotion)))

(reflex {@self emotion [k gratitude] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] 0.4 ?emotion)))

(reflex {@self emotion [k affection] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] 0.5 ?emotion)))

(reflex {@self emotion [k admiration] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k warmth] 0.2 ?emotion)
    (feel-stance ?focus [k esteem] 0.5 ?emotion)))

; Concern for another, felt again and again, is how caring for him grows.
(reflex {@self emotion [k sympathy] ?focus}:?emotion
  (when (or (dirty-born) (dirty-cause)))
  (when (is-object ?focus))
  (when (not (eq ?focus @self)))
  (effects
    (feel-stance ?focus [k care] 0.1 ?emotion)))
