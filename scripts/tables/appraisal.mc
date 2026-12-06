; ----------------------------------------------------------------------------
; appraisal.mc - the tables the engine's appraisal and memory read after the
; corpus load (load_appraisal_tables): the signal dims and their bands, the
; default salience per clock, and the identity-bearing belief labels.
; ----------------------------------------------------------------------------

(define-list salience_tuning
  default-salience-realtime  1440
  default-salience-jump     43200)

; Each row is a stance dim, a kind of stance-dim (concepts.mon), and its order is its column. A
; feeling holds until felt again: one experience of strength |felt| pulls it toward its pole by
; rate x stiffness x |felt|, times negativity when the experience is negative. th0..th2: band
; thresholds, 0 = absent.
(define-table signal_dim (fields dim range rate negativity th0 th1 th2)
  (record [k warmth]     signed   0.2 1.5 0.20 0.60 0)
  (record [k esteem]     signed   0.2 1.5 0.20 0.60 0)
  (record [k trust]      signed   0.2 1.5 0.20 0.60 0)
  (record [k attraction] unsigned 0.2 1.5 0.20 0.60 0.85)
  (record [k dread]      unsigned 0.2 1.5 0.20 0.60 0.85)
  (record [k care]       signed   0.2 1.5 0.20 0.60 0))

; Per-dim band verbs: neg level -1,-2; pos level +1..+3; `_` = absent.
(define-table signal_verbs (fields dim neg0 neg1 pos0 pos1 pos2)
  (record [k warmth]     dislike  detest  like    adore  _)
  (record [k esteem]     disdain  despise admire  revere _)
  (record [k trust]      distrust mistrust trust  rely   _)
  (record [k attraction] _        _       fancy   desire crave)
  (record [k dread]      _        _       wary    dread  terror)
  (record [k care]       begrudge wish-ill cherish love   _))

; A feeling that barely moves while @self holds {@self <relation> target}, or a bond refining it: an
; experience on dim moves it by stiffness of its step (the least of the relations held). Care toward
; every parent, child, sibling and spouse is stiff, so the level a stamp sets is the level that counts.
(define-table stance_stiffness (fields relation dim stiffness)
  (record parent  [k care] 0.2)
  (record child   [k care] 0.2)
  (record sibling [k care] 0.2)
  (record spouse  [k care] 0.2))

; The bonds msim's stance census sorts each man's ties by, closest first: a tie counts under the
; first bond he holds the other in, or a bond refining it.
(define-table stance_census_bonds (fields bond)
  (record spouse)
  (record fiancee)
  (record lover)
  (record parent)
  (record child)
  (record sibling)
  (record close-to)
  (record friend)
  (record acquaintance))

; A committed {@self <label> [<target>]} belief matching a row adds `weight`
; to the identity-anchor accumulator; tar filters the target kind, `_` = any.
(define-table identity_driver (fields label weight tar)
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
  (record home         0.4 _)
  (record pressure     0.3 _))
