; ----------------------------------------------------------------------------
; mood - felt life: contentment, agitation and stress, settled whenever a feeling is felt, stirred,
; moved or closed, and at sleep.
;
; Each stands at a baseline and is drawn off it by what @self feels now: contentment by the
; valence and agitation by the arousal of his feelings, each weighted by how strongly it is felt,
; the more the more he feels; stress is the load of his held feelings, those whose situation is
; still open. A mood with nothing felt under it is back at its baseline: contentment's is his
; circumstance (contentment-baseline), agitation's his temperament, stress's none.
; ----------------------------------------------------------------------------

; How pleasant (valence -1..1) and how rousing (arousal 0..1) each feeling is, and how much a held
; one loads him (stress 0..1).
(define-table emotion-affect (fields kind valence arousal stress)
  (record joy          1.0  0.6  0.0)
  (record pride        1.0  0.5  0.0)
  (record hope         1.0  0.4  0.0)
  (record relief       1.0  0.2  0.0)
  (record gratitude    1.0  0.3  0.0)
  (record affection    1.0  0.3  0.0)
  (record admiration   1.0  0.4  0.0)
  (record longing      0.7  0.6  0.0)
  (record grief       -1.0  0.2  0.7)
  (record distress    -1.0  0.7  0.6)
  (record anger       -1.0  0.9  0.7)
  (record fear        -1.0  0.9  0.8)
  (record shame       -1.0  0.4  0.6)
  (record guilt       -1.0  0.4  0.6)
  (record humiliation -1.0  0.6  0.8)
  (record envy        -1.0  0.6  0.5)
  (record jealousy    -1.0  0.7  0.5)
  (record disgust     -1.0  0.5  0.0)
  (record contempt    -1.0  0.4  0.0)
  (record surprise     0.0  0.8  0.0)
  (record anxiety     -0.6  0.6  0.5))

; (mood-states) - @self's mood: his contentment, agitation and stress beliefs.
(define-func mood-states ()
  (every {@self contentment|agitation|stress ?}))

(define-func emotion-valence (?kind)
  (flip (table-match emotion-affect kind ?kind valence ?v) ?v 0.0))

(define-func emotion-arousal (?kind)
  (flip (table-match emotion-affect kind ?kind arousal ?a) ?a 0.0))

(define-func emotion-stress (?kind)
  (flip (table-match emotion-affect kind ?kind stress ?s) ?s 0.0))

; A mood value is kept to hundredths.
(define-func mood-grain (?x)
  (* (floor (+ (* ?x 100.0) 0.5)) 0.01))

; Where agitation rests with nothing felt: the mean for a man of middling volatility, higher for a
; volatile one.
(define-const k-agitation-rest 0.5)

(define-const k-agitation-volatility-weight 0.4)

(define-func agitation-rest ()
  (any /most-substantial {@self volatility ?volatility=0.5})
  (clamp (+ k-agitation-rest (* (- ?volatility 0.5) k-agitation-volatility-weight)) 0.0 1.0))

; (settle-mood) - @self's mood as his feelings leave it now. Each value is written only when it
; moves by a grain.
(define-func settle-mood ()
  (bind ?felt (sum-over ?e {@self emotion ? ?} (emotion-intensity ?e)))
  (bind ?pull (clamp ?felt 0.0 1.0))
  (bind ?content-rest (contentment-baseline))
  (bind ?agitation-rest (agitation-rest))
  (bind ?content ?content-rest)
  (bind ?agitation ?agitation-rest)
  (if (> ?felt 0.0)
      (then
        (bind ?valence (/ (sum-over ?e {@self emotion ?kind ?} (* (emotion-intensity ?e) (emotion-valence ?kind)))
                          ?felt))
        (bind ?arousal (/ (sum-over ?e {@self emotion ?kind ?} (* (emotion-intensity ?e) (emotion-arousal ?kind)))
                          ?felt))
        (bind ?content (+ ?content-rest (* ?pull (- (* (+ ?valence 1.0) 0.5) ?content-rest))))
        (bind ?agitation (+ ?agitation-rest (* ?pull (- ?arousal ?agitation-rest))))))
  (bind ?load (sum-over ?e {@self emotion ?kind ?}
                (flip (feeling-held ?e) (* (emotion-intensity ?e) (emotion-stress ?kind)) 0.0)))
  (bind ?content (mood-grain (clamp ?content 0.0 1.0)))
  (bind ?agitation (mood-grain (clamp ?agitation 0.0 1.0)))
  (bind ?stress (mood-grain (clamp ?load 0.0 1.0)))
  (any /most-substantial {@self contentment ?was-content=-1.0})
  (any /most-substantial {@self agitation ?was-agitation=-1.0})
  (any /most-substantial {@self stress ?was-stress=-1.0})
  (if (not (= ?was-content ?content)) (then (set-self-state contentment ?content)))
  (if (not (= ?was-agitation ?agitation)) (then (set-self-state agitation ?agitation)))
  (if (not (= ?was-stress ?stress)) (then (set-self-state stress ?stress))))

; At sleep a feeling that has run its course ends, and so does one whose every cause is forgotten;
; the night settles the mood.
(define-func /sleep settle-mood-at-night ()
  (end-where ?e {@self emotion ? ?} (not (has-live-cause ?e)))
  (end-where ?e {@self emotion ? ?} (< (emotion-strength ?e) k-felt-floor))
  (settle-mood))

; ---- contentment's baseline -------------------------------------------------
; Where contentment rests: from personality (enthusiasm up, withdrawal down), material standing
; (wealth), social embedding (belonging), drinking (a lax sobriety band and craving), employment and a
; frayed or isolated leisure.
(define-const k-contentment-neutral 0.50)
(define-const k-contentment-affect-weight 0.26)
(define-const k-contentment-wealth-div 3.0)
(define-const k-contentment-belonging-div 5.0)
(define-const k-contentment-lax-drink-penalty -0.125)
(define-const k-contentment-craving-penalty -0.12)
(define-const k-contentment-jobless-penalty -0.08)
(define-const k-contentment-frayed-penalty -0.06)
(define-const k-contentment-isolated-penalty -0.08)

(define-func contentment-baseline ()
  (any /most-substantial {@self enthusiasm ?enthusiasm=0.5})
  (any /most-substantial {@self withdrawal ?withdrawal=0.5})
  (any /most-substantial {@self belonging ?belonging=0.5})
  (any /most-substantial {@self wealth ?wealth=0.5})
  (any /most-substantial {@self sobriety ?sobriety=@nothing})
  (bind ?disposition (+ k-contentment-neutral
                        (* (- ?enthusiasm 0.5) k-contentment-affect-weight)
                        (* (- 0.5 ?withdrawal) k-contentment-affect-weight)
                        (/ (- ?wealth 0.5) k-contentment-wealth-div)))
  (bind ?circumstance (+ (/ (- ?belonging 0.5) k-contentment-belonging-div)
                         (flip (eq ?sobriety lax) k-contentment-lax-drink-penalty 0.0)
                         (* (prob {@self craving ?}) k-contentment-craving-penalty)
                         (* (- 1.0 (prob {@self job ?})) k-contentment-jobless-penalty)))
  (bind ?leisure (+ (* (prob {@self ease frayed}) k-contentment-frayed-penalty)
                    (* (prob {@self company isolated}) k-contentment-isolated-penalty)))
  (clamp (+ ?disposition ?circumstance ?leisure) 0.0 1.0))

; shown-mood (define-func /mood) - @self's mood as a host colours him, [<valence -1..1> <arousal 0..1>]:
; his contentment off its neutral middle and his agitation, a mood not yet settled neutral and calm.
(define-func /mood shown-mood ()
  (any /most-substantial {@self contentment ?contentment=0.5})
  (any /most-substantial {@self agitation ?agitation=0.0})
  [(- (* 2.0 ?contentment) 1.0) ?agitation])
