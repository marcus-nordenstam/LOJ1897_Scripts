; ----------------------------------------------------------------------------
; classify-favourite-food - the dish @self holds the warmest, once one is warm enough to be liked;
; none until then.
; ----------------------------------------------------------------------------

(think classify-favourite-food
  (belief {@self like-feeling|dislike-feeling roast-beef|mutton|pie|fish|oyster|curry|pickles|pudding|bread|cheese-food}
    (effects
      (mint-argmax {@self favourite} k-favourite-warmth-min @nothing
        roast-beef   (stance roast-beef warmth)
        mutton       (stance mutton warmth)
        pie          (stance pie warmth)
        fish         (stance fish warmth)
        oyster       (stance oyster warmth)
        curry        (stance curry warmth)
        pickles      (stance pickles warmth)
        pudding      (stance pudding warmth)
        bread        (stance bread warmth)
        cheese-food  (stance cheese-food warmth)))))
