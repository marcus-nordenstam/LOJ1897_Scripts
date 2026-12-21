; ----------------------------------------------------------------------------
; appraisal.mc - the tables the engine's appraisal and memory read, handed in by
; funcs/configure.mc: the signal dims and their bands, the
; default salience per clock, and the identity-bearing belief labels.
; ----------------------------------------------------------------------------

(define-list salience-tuning
  default-salience-realtime  1440
  default-salience-jump     43200)

; Each row is a stance dim, a kind of stance-dim (concepts.mon), and its order is its column. A
; feeling holds until felt again: one experience of strength |felt| pulls it toward its pole by
; rate x stiffness x |felt|, times negativity when the experience is negative. th0..th2: band
; thresholds, 0 = absent.
(define-table signal-dim (fields dim range rate negativity th0 th1 th2)
  (record warmth     signed   0.2 1.5 0.20 0.60 0)
  (record esteem     signed   0.2 1.5 0.20 0.60 0)
  (record trust      signed   0.2 1.5 0.20 0.60 0)
  (record attraction unsigned 0.2 1.5 0.20 0.60 0.85)
  (record dread      unsigned 0.2 1.5 0.20 0.60 0.85)
  (record care       signed   0.2 1.5 0.20 0.60 0))

; Per-dim band verbs: neg level -1,-2; pos level +1..+3; `_` = absent.
(define-table signal-verbs (fields dim neg0 neg1 pos0 pos1 pos2)
  (record warmth     dislike  detest  like    adore  _)
  (record esteem     disdain  despise admire  revere _)
  (record trust      distrust mistrust trust  rely   _)
  (record attraction _        _       fancy   desire crave)
  (record dread      _        _       wary    dread  terror)
  (record care       begrudge wish-ill cherish love   _))

; Each row is a band of a feeling that varies in strength: the band's kind, the feeling it is a band of
; (its parent in concepts.mon, the feeling itself its middle), the strength it begins at, and the
; strength one told it is taken at. A man's own feeling is said by the band its strength reaches; one
; told of another's runs at the band's told strength.
(define-table feeling-bands (fields band feeling from told)
  (record irritation    anger       0.0  0.2)
  (record anger         anger       0.35 0.5)
  (record fury          anger       0.7  0.85)
  (record apprehension  fear        0.0  0.2)
  (record fear          fear        0.35 0.5)
  (record horror        fear        0.7  0.85)
  (record sorrow        grief       0.0  0.2)
  (record grief         grief       0.35 0.5)
  (record anguish       grief       0.7  0.85)
  (record embarrassment humiliation 0.0  0.2)
  (record humiliation   humiliation 0.35 0.5)
  (record mortification humiliation 0.7  0.85)
  (record discomfort    shame       0.0  0.2)
  (record shame         shame       0.35 0.5)
  (record disgrace      shame       0.7  0.85)
  (record regret        guilt       0.0  0.2)
  (record guilt         guilt       0.35 0.5)
  (record remorse       guilt       0.7  0.85)
  (record gladness      joy         0.0  0.2)
  (record joy           joy         0.35 0.5)
  (record elation       joy         0.7  0.85)
  (record covetousness  envy        0.0  0.2)
  (record envy          envy        0.35 0.5)
  (record rancour       envy        0.7  0.85))

; A feeling that barely moves while @self holds {@self <relation> target}, or a bond refining it: an
; experience on dim moves it by stiffness of its step (the least of the relations held). Care toward
; every parent, child, sibling and spouse is stiff, so the level a stamp sets is the level that counts.
(define-table stance-stiffness (fields relation dim stiffness)
  (record parent  care 0.2)
  (record child   care 0.2)
  (record sibling care 0.2)
  (record spouse  care 0.2))

; The bonds msim's stance census sorts each man's ties by, closest first: a tie counts under the
; first bond he holds the other in, or a bond refining it.
(define-table stance-census-bonds (fields bond)
  (record spouse)
  (record fiancee)
  (record lover)
  (record parent)
  (record child)
  (record sibling)
  (record close-friend)
  (record friend)
  (record acquaintance))

; A committed {@self <label> [<target>]} belief matching a row adds `weight`
; to the identity-anchor accumulator; tar filters the target kind, `_` = any.
(define-table identity-driver (fields label weight tar)
  (record mother       0.7 _)
  (record father       0.7 _)
  (record child        0.7 _)
  (record sibling      0.5 _)
  (record cousin       0.3 _)
  (record spouse       0.7 _)
  (record lover        0.5 _)
  (record friend       0.3 _)
  (record role         1.0 _)
  (record value        0.8 _)
  (record admire       0.4 _)
  (record revere       0.4 _)
  (record job          0.6 _)
  (record class-situation 0.6 _)
  (record nationality  0.5 _)
  (record birthplace   0.4 _)
  (record home         0.4 _))
