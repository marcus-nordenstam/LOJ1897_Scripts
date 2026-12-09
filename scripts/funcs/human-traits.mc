; ----------------------------------------------------------------------------
; human-traits.mc - the genetic layer every human is minted with, shared by the
; three ways a human comes into being: a FOUNDER (make-human, parentless), an
; IMMIGRANT (make-human again, parentless for now) and a NEWBORN (the GIVE-BIRTH
; action, two parents).
;
; The ONLY thing that differs between them is the value of one trait: a
; parentless human samples the population distribution, a child blends its
; parents. That difference lives in (trait-value ..) / (inherit-trait ..) and
; nowhere else, so the table walk, the accentuation pass and the seeding order
; are written once.
;
; An unsubstantial ?mother / ?father means parentless - both parents are read
; together, since a half-known lineage is not a lineage.
; ----------------------------------------------------------------------------

; The continuous genetic traits (Big-Five aspects + devoutness + dark tetrad +
; attractiveness + physical + eyesight). mean is sex-conditioned (strength / endurance dimorphic; the rest 0.5);
; every trait samples N(mean, sigma) clamped 0..1.
(define-table continuous_traits
  (fields trait mean-male mean-female sigma)
  (record openness         0.5  0.5  0.15)
  (record intellect        0.5  0.5  0.15)
  (record industriousness  0.5  0.5  0.15)
  (record orderliness      0.5  0.5  0.15)
  (record enthusiasm       0.5  0.5  0.15)
  (record assertiveness    0.5  0.5  0.15)
  (record compassion       0.5  0.5  0.15)
  (record politeness       0.5  0.5  0.15)
  (record volatility       0.5  0.5  0.15)
  (record withdrawal       0.5  0.5  0.15)
  (record devoutness       0.5  0.5  0.15)
  (record narcissism       0.5  0.5  0.15)
  (record machiavellianism 0.5  0.5  0.15)
  (record psychopathy      0.5  0.5  0.15)
  (record sadism           0.5  0.5  0.15)
  (record attractiveness   0.5  0.5  0.15)
  (record strength         0.6  0.4  0.15)
  (record dexterity        0.5  0.5  0.15)
  (record agility          0.5  0.5  0.15)
  (record endurance        0.55 0.45 0.15)
  (record eyesight         0.5  0.5  0.15))

(define-table eye_color_dist
  (fields value weight)
  (record [k brown-eyed] 4)
  (record [k blue-eyed]  4)
  (record [k green-eyed] 2)
  (record [k hazel-eyed] 2)
  (record [k grey-eyed]  1))

(define-table hair_color_dist
  (fields value weight)
  (record [k brown-haired]  5)
  (record [k black-haired]  3)
  (record [k blonde]        2)
  (record [k auburn-haired] 1)
  (record [k red-haired]    1))

(define-table height_dist
  (fields value weight)
  (record [k short]  1)
  (record [k medium-height] 4)
  (record [k tall]   1))

(define-table girth_dist
  (fields value weight)
  (record [k thin]   1)
  (record [k medium-girth] 4)
  (record [k fat]    2))

; The school a hand is taught in follows the schooling a class buys.
(define-table handwriting_upper_dist
  (fields value weight)
  (record [k copperplate] 4)
  (record [k spencerian]  2)
  (record [k italic]      2))
(define-table handwriting_middle_dist
  (fields value weight)
  (record [k commercial] 4)
  (record [k round-hand] 2)
  (record [k copperplate] 1))
(define-table handwriting_lower_dist
  (fields value weight)
  (record [k schoolroom] 3)
  (record [k scrawl]     3))
(define-table handwriting_schools
  (fields school)
  (record [k copperplate])
  (record [k spencerian])
  (record [k round-hand])
  (record [k commercial])
  (record [k italic])
  (record [k schoolroom])
  (record [k scrawl]))
; What a school's hands range over: slant in degrees, weight as stroke thickening, letter and
; line spacing in points added, regularity 0 (shaky) to 1 (even). A hand is dealt from the
; middle of each range, bell-shaped, and never outside it.
(define-table handwriting_aspect_bounds
  (fields school slant-lo slant-hi weight-lo weight-hi
          letter-lo letter-hi line-lo line-hi regularity-lo regularity-hi)
  (record [k copperplate]  15.0 30.0 -0.05 0.10 -0.5 1.0  0.0 2.0 0.80 0.95)
  (record [k spencerian]   20.0 40.0 -0.10 0.05  0.0 1.5  0.0 3.0 0.75 0.95)
  (record [k round-hand]    5.0 20.0  0.00 0.15 -0.5 1.0  0.0 2.0 0.80 0.95)
  (record [k commercial]   10.0 35.0  0.00 0.20 -1.0 2.0 -1.0 3.0 0.55 0.80)
  (record [k italic]        0.0 10.0 -0.05 0.10 -0.5 1.5  0.0 3.0 0.70 0.90)
  (record [k schoolroom]   -5.0 15.0  0.05 0.25  0.0 2.0  0.0 4.0 0.45 0.70)
  (record [k scrawl]      -15.0 45.0  0.00 0.30 -1.0 4.0 -2.0 6.0 0.15 0.45))
(define-table appearance_dist
  (fields value weight)
  (record [k ugly]          1)
  (record [k plain-looking] 4)
  (record [k beautiful]     2))


; One CONTINUOUS genetic trait (the Big-Five aspects, the dark tetrad,
; attractiveness, the physicals). Parentless: N(mean, sigma) about the
; sex-conditioned population centre. With parents: the mid-parent blend plus a
; pull toward the child's OWN sex-mean, so a daughter of a strong father is
; somewhat strong but still below the male centre. The remaining weight on the
; mean is what keeps population SD near sigma instead of collapsing generation
; over generation.
(define-func trait-value (?trait ?mean ?sigma ?mother ?father)
  (tolerate (and (substantial ?mother) (substantial ?father))): ?has-parents
  (flip ?has-parents
        (clamp (+ (* k-trait-heritability (attr ?mother ?trait))
                  (* k-trait-heritability (attr ?father ?trait))
                  (* (- 1.0 (* 2.0 k-trait-heritability)) ?mean)
                  (sample-gaussian 0.0 ?sigma))
               0.0 1.0)
        (clamp (sample-gaussian ?mean ?sigma) 0.0 1.0)))

; A parent's value of a trait: the attr itself, or the kind of ?value-kind its descriptor holds.
(define-func parent-trait (?parent ?trait ?value-kind)
  (cond (case (substantial ?value-kind) (qualities-value (attr ?parent ?trait) ?value-kind))
        (else (attr ?parent ?trait))))

; One SINGULAR kind-typed trait (appearance, girth, height, hair colour, eye colour).
; A child takes its mother's, its father's, or a fresh draw, at even odds; a parentless
; human always takes the draw. ?value-kind names the kind a descriptor trait's parents
; pass on (@nothing for a kind attr). ?sampled is the caller's draw from that trait's
; own distribution table - the tables differ per trait, so the draw cannot be
; made here.
(define-func inherit-trait (?trait ?value-kind ?sampled ?mother ?father)
  (tolerate (and (substantial ?mother) (substantial ?father))): ?has-parents
  (if ?has-parents
    (then
      (random-int 0 2): ?pick
      (switch ?pick
        (on 0 (parent-trait ?mother ?trait ?value-kind))
        (on 1 (parent-trait ?father ?trait ?value-kind))
        (else ?sampled)))
    (else ?sampled)))

; The sex-conditioned population centre for one continuous trait, off its row.
; Most traits are not dimorphic and carry the same figure in both columns.
(define-func sex-trait-mean (?gender ?mean-male ?mean-female)
  (flip (= ?gender [k male]) ?mean-male ?mean-female))

; Write every continuous genetic trait onto ?h.
(define-func seed-continuous-traits (?h ?gender ?mother ?father)
  (for-each-row continuous_traits
      [/trait ?t] [/mean-male ?mm] [/mean-female ?mf] [/sigma ?sg]
    (sex-trait-mean ?gender ?mm ?mf): ?mean
    (set-attr ?h ?t (trait-value ?t ?mean ?sg ?mother ?father))))

; Give every human a recognisable profile: one clearly above-normal and one
; clearly below-normal trait. A normal distribution keeps ~68% of a population
; within 1 SD, and the mid-parent blend holds later generations there, so
; without this almost nobody stands out. It AMPLIFIES whichever extremes the
; sampling already produced rather than imposing new ones, so an inherited
; tendency survives the regression toward the mean; the two traits pushed differ
; per human, so population means stay put. The jitter spreads the forced
; standouts instead of piling them on the threshold.
(define-func accentuate-traits (?h ?gender)
  (bind @nothing ?hi-trait)
  (bind 0.0 ?hi-mean)
  (bind -2.0 ?hi-dev)
  (bind @nothing ?lo-trait)
  (bind 0.0 ?lo-mean)
  (bind 2.0 ?lo-dev)
  (for-each-row continuous_traits
      [/trait ?t] [/mean-male ?mm] [/mean-female ?mf]
    (sex-trait-mean ?gender ?mm ?mf): ?mean
    (- (attr ?h ?t) ?mean): ?dev
    (if (> ?dev ?hi-dev)
      (then (bind ?t ?hi-trait) (bind ?mean ?hi-mean) (bind ?dev ?hi-dev)))
    (if (< ?dev ?lo-dev)
      (then (bind ?t ?lo-trait) (bind ?mean ?lo-mean) (bind ?dev ?lo-dev))))
  (if (and (substantial ?hi-trait) (< ?hi-dev k-standout-delta))
    (then
      (set-attr ?h ?hi-trait
        (clamp (+ ?hi-mean k-standout-delta (* (rng-unit) k-standout-jitter)) 0.0 1.0))))
  ; The low pick is only distinct from the high pick when the table has two rows
  ; to choose between; with one it would undo the push just made.
  (if (and (substantial ?lo-trait)
           (not (= ?lo-trait ?hi-trait))
           (> ?lo-dev (- 0.0 k-standout-delta)))
    (then
      (set-attr ?h ?lo-trait
        (clamp (- ?lo-mean k-standout-delta (* (rng-unit) k-standout-jitter)) 0.0 1.0)))))

; The school ?h is taught to write in: a child learns its mother's, anyone else the one
; its class buys.
(define-func handwriting-school (?class ?mother)
  (bind @nothing ?school)
  (if (substantial ?mother)
    (then
      (for-each-row handwriting_schools [/school ?s]
        (if (is-a (attr ?mother handwriting) ?s) (then (bind ?s ?school) (break)))))
    (else
      (bind (table-sample-weighted (switch (kind ?class)
                                     (on [k upper] handwriting_upper_dist)
                                     (on [k middle] handwriting_middle_dist)
                                     (else handwriting_lower_dist))
                                   value weight)
            ?school)))
  ?school)

; One aspect of a hand: a bell-shaped draw about the middle of [?lo ?hi], clamped to it.
(define-func deal-hand-aspect (?lo ?hi)
  (clamp (sample-gaussian (* 0.5 (+ ?lo ?hi)) (* 0.25 (- ?hi ?lo))) ?lo ?hi))

; ?h's own hand: a leaf of its school no other human holds, and the aspects it is written
; with, dealt within the school's bounds.
(define-func seed-handwriting (?h ?class ?mother)
  (handwriting-school ?class ?mother): ?school
  (set-attr ?h handwriting (random-unheld-subkind ?school [k human] handwriting))
  (for-each-row handwriting_aspect_bounds
      [/school ?s] [/slant-lo ?slant-lo] [/slant-hi ?slant-hi]
      [/weight-lo ?weight-lo] [/weight-hi ?weight-hi]
      [/letter-lo ?letter-lo] [/letter-hi ?letter-hi] [/line-lo ?line-lo] [/line-hi ?line-hi]
      [/regularity-lo ?regularity-lo] [/regularity-hi ?regularity-hi]
    (if (is-a ?school ?s)
      (then
        (set-attr ?h hand-slant (deal-hand-aspect ?slant-lo ?slant-hi))
        (set-attr ?h hand-weight (deal-hand-aspect ?weight-lo ?weight-hi))
        (set-attr ?h hand-letter-spacing (deal-hand-aspect ?letter-lo ?letter-hi))
        (set-attr ?h hand-line-spacing (deal-hand-aspect ?line-lo ?line-hi))
        (set-attr ?h hand-regularity (deal-hand-aspect ?regularity-lo ?regularity-hi))
        (break)))))

; Write every singular kind-typed trait onto ?h. Each is drawn from its own
; distribution table; with parents the draw is one of three even chances against
; the parents' own values.
(define-func seed-singular-traits (?h ?mother ?father)
  (set-attr ?h appearance
    (inherit-trait appearance @nothing (table-sample-weighted appearance_dist value weight)
                   ?mother ?father))
  (set-attr ?h girth
    (inherit-trait girth @nothing (table-sample-weighted girth_dist value weight)
                   ?mother ?father))
  (set-attr ?h height
    (inherit-trait height @nothing (table-sample-weighted height_dist value weight)
                   ?mother ?father))
  (set-attr ?h hair
    (compose-qualities [k head-hair]
      (inherit-trait hair [k hair-color] (table-sample-weighted hair_color_dist value weight)
                     ?mother ?father)))
  (set-attr ?h eyes
    (compose-qualities [k eye]
      (inherit-trait eyes [k eye-color] (table-sample-weighted eye_color_dist value weight)
                     ?mother ?father))))

; THE genetic layer: everything a human inherits or is dealt at the moment it
; exists. The one call every creation path makes - founder and immigrant with
; unsubstantial parents, newborn with both.
(define-func seed-human-genetics (?h ?gender ?mother ?father)
  (seed-singular-traits ?h ?mother ?father)
  (seed-looks ?h ?gender)
  (seed-continuous-traits ?h ?gender ?mother ?father)
  (accentuate-traits ?h ?gender)
  (set-attr ?h chronotype (clamp (sample-gaussian 0.0 k-chronotype-sigma-hours)
                                 (- 0.0 k-chronotype-max-hours) k-chronotype-max-hours)))

; The body at rest: the drives run_physiology advances from here.
(define-func seed-human-vitals (?h)
  (set-attr ?h adrenaline 0)
  (set-attr ?h fatigue 0)
  (set-attr ?h sleepiness 0)
  (set-attr ?h hunger 0)
  (set-attr ?h appetite 0)
  (set-attr ?h pain 0)
  (set-attr ?h strain 0)
  (set-attr ?h tedium 0)
  (set-attr ?h social-hunger 0))

; An NPC starts sober and unhooked; DRINK and PLAY-GAME move these from here.
(define-func seed-npc-habits (?h)
  (set-attr ?h intoxication 0)
  (set-attr ?h gambling-addiction 0))

(define-const k-chronotype-sigma-hours 0.5)

(define-const k-chronotype-max-hours 1.0)

; The genetic model (human-traits.mc's authored knobs). heritability is the weight
; each PARENT carries in a newborn's continuous traits; what is left over pulls the
; child toward its own sex-mean, which is what holds population SD steady instead of
; collapsing generation over generation. The standout figures are the accentuation
; pass: how far past its mean a human's most extreme trait is pushed (~1.3 SD), and
; the spread that keeps forced standouts off the threshold.
(define-const k-trait-heritability 0.3)   ; per parent; 0.6 of the child, 0.4 the mean

(define-const k-standout-delta 0.20)

(define-const k-standout-jitter 0.12)

(define-const k-notable-nose-chance 0.25)

(define-const k-born-lame-chance 0.02)

(define-const k-born-lame-least 0.4)

; A full head of his hair's colour, cut and dressed as a man's or a woman's, and one nose in four
; worth noting.
(define-func deal-features (?h ?gender)
  (rng-stream features)
  (bind (cond (case (eq ?gender [k male])
                    (compose-qualities [k head-hair] [k full-head]
                                   (table-sample-weighted hair_length_dist value male)
                                   (table-sample-weighted hair_style_dist value male)))
              (else (compose-qualities [k head-hair] [k full-head]
                                   (table-sample-weighted hair_length_dist value female)
                                   (table-sample-weighted hair_style_dist value female))))
        ?dressed)
  (set-attr ?h hair (refine-qualities (attr ?h hair) ?dressed))
  (if (chance k-notable-nose-chance)
      (then (set-attr ?h nose (compose-qualities [k nose] (table-sample-weighted nose_shape_dist value weight))))))

; At birth a woman's face is clean and his features are dealt; a man is dealt a lasting lameness rarely,
; and every one his stride (looks.mc).
(define-func seed-looks (?h ?gender)
  (rng-stream looks)
  (deal-features ?h ?gender)
  (if (eq ?gender [k female])
      (then (set-attr ?h facial-hair [q clean-shaven])))
  (if (chance k-born-lame-chance)
      (then (set-attr ?h lameness (+ k-born-lame-least (* (- 1.0 k-born-lame-least) (rng-unit))))))
  (deal-stride ?h ?gender))
