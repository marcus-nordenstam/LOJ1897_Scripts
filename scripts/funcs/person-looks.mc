; ----------------------------------------------------------------------------
; person-looks - what the renderer shows of a person: the names of his skin, eyes, hair, hair colour and
; beard, held in his own attrs (skin-look ..) from the moment he is made, so he is shown the same for good.
; Whoever is designed with a look is seen as its words say (name-looks). Any look not designed is chosen once
; (choose-looks): of those that suit his ancestry, sex and age (tables/person-odds.mc), one whose words
; (tables/look-words.mc) fit how he is seen best. One is chosen anew only when he changes: his beard grown,
; his hair thinned (age.mc).
; ----------------------------------------------------------------------------

(define-const k-no-look "none")

(define-func (look-says ?words-table ?look)
  (bind ?found @nothing)
  (for-each-row ?words-table /(look ?named) /(says ?says)
    (if (eq ?named ?look) (then (bind ?found ?says) (break))))
  ?found)

; How many of ?words the look ?look is called.
(define-func (words-met ?words-table ?look ?words)
  (bind ?met 0)
  (look-says ?words-table ?look): ?says
  (if (substantial ?says)
    (then
      (for-each ?said ?says
        (for-each ?word ?words
          (if (eq ?said ?word) (then (bind ?met (+ ?met 1))))))))
  ?met)

; Of ?looks, [<look> <the look its words are under> <how many it meets>] of the one that suits ?h and meets most of ?words;
; @nothing when none suits him. ?ages: whether it must suit how old his face looks too.
(define-func (best-look ?looks ?words-table ?words ?h ?ages)
  (attr ?h ancestry): ?ancestry
  (attr ?h gender): ?gender
  (face-oldness (attr ?h age)): ?oldness
  (bind ?best @nothing)
  (bind ?most -1)
  (bind ?equals 0)
  (for-each-row ?looks
      /(look ?look) /(named-by ?named) /(ancestry ?a) /(gender ?g) /(youngest ?young) /(oldest ?old)
    (if (and (eq ?a ?ancestry) (eq ?g ?gender)
             (or (not ?ages) (and (>= ?oldness ?young) (<= ?oldness ?old))))
      (then
        (words-met ?words-table ?named ?words): ?met
        (if (> ?met ?most)
          (then (bind ?most ?met) (bind ?equals 0)))
        (if (= ?met ?most)
          (then
            (bind ?equals (+ ?equals 1))
            (if (= (random-int 1 ?equals) 1)
              (then (bind ?best [?look ?named ?met]))))))))
  ?best)

; What ?h's facial hair is called: its kind and its style.
(define-func (beard-words-of ?h)
  (attr ?h facial-hair): ?beard
  (bind ?kind clean-shaven)
  (if (substantial ?beard)
    (then
      (for-each-row facial-hair-dist /(value ?worn)
        (if (qualities-includes ?beard (compose-qualities ?worn))
          (then (bind ?kind ?worn) (break))))))
  (if (eq ?kind clean-shaven)
    (then [?kind])
    (else [?kind (qualities-value ?beard hair-style)])))

(define-func (named-look ?best) (flip (substantial ?best) (head ?best) k-no-look))

; The hair colour called ?color: that of the skin chosen when it is called so, else the first that is.
(define-func (hair-color-called ?of-skin ?color)
  (bind ?chosen ?of-skin)
  (if (= (words-met hair-color-words ?of-skin [?color]) 0)
    (then
      (for-each-row hair-color-words /(look ?look) /(says ?says)
        (if (> (words-met hair-color-words ?look [?color]) 0)
          (then (bind ?chosen ?look) (break))))))
  ?chosen)

; Of the skins that suit ?h, one whose hair is called ?color, else the colour nearest to it.
(define-func (skin-with-hair ?h ?color)
  (best-look skin-looks hair-color-words [?color] ?h @true): ?best
  (check (substantial ?best))
  (flip (> (nth 2 ?best) 0)
        ?best
        (best-look skin-looks hair-color-words
                   [(flip (eq ?color brown-haired) black-haired brown-haired)] ?h @true)))

(define-func (choose-hair ?h)
  (rng-stream shown-looks)
  (attr ?h hair): ?hair
  (set-attr ?h hair-look
    (named-look (best-look hair-looks hair-words
                           [(qualities-value ?hair hair-amount) (qualities-value ?hair hair-length)
                            (qualities-value ?hair hair-style)] ?h @false))))

(define-func (choose-beard ?h)
  (rng-stream shown-looks)
  (set-attr ?h beard-look (named-look (best-look beard-looks beard-words (beard-words-of ?h) ?h @false))))

; Every look ?h does not have yet; his ancestry, sex, age and what others see of him are settled.
(define-func (choose-looks ?h)
  (rng-stream shown-looks)
  (qualities-value (attr ?h hair) hair-color): ?color
  (bind ?with-skin k-no-look)
  (if (unsubstantial (attr ?h skin-look))
    (then
      (skin-with-hair ?h ?color): ?skin
      (set-attr ?h skin-look (head ?skin))
      (bind ?with-skin (nth 1 ?skin))))
  (if (unsubstantial (attr ?h hair-color-look))
    (then (set-attr ?h hair-color-look (hair-color-called ?with-skin ?color))))
  (if (unsubstantial (attr ?h eye-look))
    (then (set-attr ?h eye-look
            (named-look (best-look eye-looks eye-words [(qualities-value (attr ?h eyes) eye-color)] ?h @false)))))
  (if (unsubstantial (attr ?h hair-look)) (then (choose-hair ?h)))
  (if (unsubstantial (attr ?h beard-look)) (then (choose-beard ?h)))
  (if (unsubstantial (attr ?h beard-color-look)) (then (set-attr ?h beard-color-look k-no-look)))
  (if (unsubstantial (attr ?h lash-look)) (then (set-attr ?h lash-look k-no-look))))

; (person-looks ?h) - all the renderer builds ?h from: his sex, the names of his skin, eyes, hair, hair colour,
; beard and lashes, "none" for nothing, how his lashes grow, how his eyelids fold, the numbers of his face, body and hands, the articles he wears, and the colour of his beard where it is not his hair's.
(define-func /person-looks (person-looks ?h)
  [(flip (eq (attr ?h gender) female) "female" "male")
   (attr ?h skin-look)
   (attr ?h eye-look)
   (attr ?h hair-look)
   (attr ?h hair-color-look)
   (attr ?h beard-look)
   (attr ?h lash-look)
   (attr-values ?h lash-style)
   (attr-values ?h eye-style)
   (attr-values ?h face-shape)
   (attr-values ?h body-shape)
   (attr-values ?h hand-shape)
   (attr-values ?h wear)
   (attr ?h beard-color-look)])

; Whoever is designed with a skin and no ancestry has one the skin suits, his own when it does.
(define-func (take-ancestry-of-skin ?h)
  (attr ?h skin-look): ?skin
  (bind ?suits @nothing)
  (if (substantial ?skin)
    (then
      (for-each-row skin-looks /(look ?look) /(ancestry ?ancestry)
        (if (and (eq ?look ?skin)
                 (or (unsubstantial ?suits) (eq ?ancestry (attr ?h ancestry))))
          (then (bind ?suits ?ancestry))))
      (if (substantial ?suits)
        (then (set-attr ?h ancestry ?suits))))))

; ?h's descriptor ?attr, of ?feature, with every word ?look is called.
(define-func (take-words ?h ?attr ?feature ?words-table ?look)
  (if (substantial ?look)
    (then
      (look-says ?words-table ?look): ?says
      (if (substantial ?says)
        (then
          (for-each ?word ?says
            (set-attr ?h ?attr
              (refine-qualities (attr ?h ?attr) (compose-qualities ?feature ?word)))))))))

; The looks ?character designs ?h with, said of him as others see them.
(define-func (name-looks ?h ?character)
  (take-words ?h hair head-hair hair-words (given ?character hair-look @nothing))
  (take-words ?h hair head-hair hair-color-words (given ?character hair-color-look @nothing))
  (take-words ?h eyes eye eye-words (given ?character eye-look @nothing))
  (given ?character beard-look @nothing): ?beard
  (given ?character beard-color-look @nothing): ?colored
  (flip (substantial ?colored) (look-says hair-color-words ?colored) @nothing): ?beard-color
  (if (substantial ?beard)
    (then
      (look-says beard-words ?beard): ?says
      (if (substantial ?says)
        (then
          (set-attr ?h facial-hair
            (flip (= (count ?says) 1)
                  (compose-qualities (head ?says))
                  (compose-qualities (head ?says)
                                 (flip (substantial ?beard-color) (head ?beard-color) (qualities-value (attr ?h hair) hair-color))
                                 (nth 1 ?says)))))))))
