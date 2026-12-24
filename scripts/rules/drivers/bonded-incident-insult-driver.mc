; ----------------------------------------------------------------------------
; bonded-incident-insult-driver (think). The impulsive SPOKEN insult: @self lashes
; out at a co-present acquaintance, uttering a barb the victim (and any bystander)
; hears - blame and hurt-feelings ride the witnessed SAY, not a minted anchor.
; The actor's impulse is gated in (when): a dispositional base
; (low-politeness x narcissism) plus displaced anger (a high current ANGER load
; from ANY source), the victim stance-weighted so the disliked and despised are
; hit most (a 0.10 floor lets displaced anger land on any acquaintance).
;
; The (do ...) block runs per ?victim (after the role binds) and tolerantly
; captures the mockable material @self holds about the victim (each capture holds
; the whole belief, or @unknown) - only what @self knows or can
; see, so the insult rests on what he knows. ?low-aspect is the single worst of the four
; amiable traits; ?volatility the hot-head extreme. The barb-ladder cells read those
; handles by context: a high anger load -> the displaced-anger lash-out (perceptual
; barbs, what is at hand); otherwise the dispositional put-down (status barbs). A
; context with no material scores every row 0, the select binds nothing, and
; nothing is said (finding a barb is a condition). rank is the roulette weight.
; ----------------------------------------------------------------------------


(define-table barb-ladder
  (capture ?girth ?height ?sobriety ?low-aspect ?volatility ?class-situation ?prestige)
  (fields context          rank  barb-eval)

  ; displaced-anger: lashing out grabs what is visible at hand.
  (record displaced-anger  3    (cond (case (matches ?girth.target fat|thin) ?girth)
                                      (case (= ?height.target short)       ?height)))
  (record displaced-anger  2    (if (= ?sobriety.target lax) (then ?sobriety)))
  (record displaced-anger  1    (cond (case (<= ?low-aspect.target 0.30) ?low-aspect)
                                      (case (>= ?volatility.target 0.70)        ?volatility)))

  ; dispositional: the narcissist's put-down is status elevation.
  (record dispositional    4    ?class-situation)
  (record dispositional    3    (if (<= ?prestige.target 0.35) (then ?prestige)))
  (record dispositional    2    (cond (case (<= ?low-aspect.target 0.30) ?low-aspect)
                                      (case (>= ?volatility.target 0.70)        ?volatility)))
  (record dispositional    1    (cond (case (matches ?girth.target fat|thin) ?girth)
                                      (case (= ?height.target short)       ?height))))

(driver bonded-incident-insult-driver
  (cooldown 1 m try-once)
  (rng-stream incidents)

  (belief {@self politeness ?politeness}
              {@self narcissism ?narcissism} 
    (role ?victim <living-human ?victim>
                  <ever-acquainted @self ?victim>
                  (spatial ?victim co-located @self)

      ; Anger load is @self-only and (emotion-load) is not cheap - compute it ONCE and
      ; derive the ladder context from it, so neither the (when) nor the per-row
      ; select-row (when) re-evaluates it.
      (bind (emotion-load anger) ?emo-load)
      (bind (flip (> ?emo-load 0.5) displaced-anger dispositional) ?emo-ctx)

      ; The actor's impulse (dispositional base + displaced anger) and the victim-
      ; stance gate are both non-belief (chance) tests, so they live in (when).
      (when (and (latch-eval (chance (+ (* (crime-scale) 0.06
                                           (- 1.0 ?politeness)
                                           ?narcissism)
                                        (* (crime-scale) 0.08 ?emo-load))))
                 (latch-eval (chance (+ 0.10
                                        (* 0.15 (+ (prob {@self dislike ?victim})
                                                   (prob {@self disdain ?victim})))
                                        (* 0.30 (+ (prob {@self detest  ?victim})
                                                   (prob {@self despise ?victim}))))))))

      ; The mockable material, read per victim; a read he has no answer to is @unknown.
      ; Each capture holds the whole belief.
      (do
        (any /most-substantial {?victim girth ?}):?girth
        (any /most-substantial {?victim height ?}):?height
        (any /most-substantial {?victim sobriety ?}):?sobriety
        (lowest /target {?victim politeness|industriousness|orderliness|compassion ?}):?low-aspect
        (any /most-substantial {?victim volatility ?}):?volatility
        (any /most-substantial <lower-class ?victim>:@o):?class-situation
        (any /most-substantial {?victim prestige ?}):?prestige)

      ; Compose the barb: context is the anger-driven ladder choice; ?barb the
      ; belief @self voices. No material in that context -> nothing binds -> silence.
      (select-row (table barb-ladder)
        (bind context ?ctx)
        (bind rank ?rank)
        (bind barb-eval ?barb)
        (when (= ?ctx ?emo-ctx))
        (score (flip (is-belief ?barb) ?rank 0))
        (policy roulette))

      ; Begun, not maintained: co-presence decides whether he says it, and once begun the line is
      ; said wherever the listener walks - the tell follows him, or fails if it cannot.
      (lint-waive begin-proposal)
      (declare-utility want)

      (effects
        (begin-intent {@self intent {@self SAY (msg /utterable /insult ?barb) ?victim}})))))
