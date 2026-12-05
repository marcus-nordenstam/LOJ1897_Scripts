; ----------------------------------------------------------------------------
; classify-favourite-food - the dish @self holds the warmest, once one is warm enough to be liked;
; none until then.
; ----------------------------------------------------------------------------

(think classify-favourite-food
  (belief {@self like|adore|dislike|detest [k roast-beef|mutton|pie|fish|oyster|curry|pickles|pudding|bread|cheese-food]}
    (effects
      (mint-argmax {@self favourite} k-favourite-warmth-min @nothing
        [k roast-beef]   (stance [k roast-beef] [k warmth])
        [k mutton]       (stance [k mutton] [k warmth])
        [k pie]          (stance [k pie] [k warmth])
        [k fish]         (stance [k fish] [k warmth])
        [k oyster]       (stance [k oyster] [k warmth])
        [k curry]        (stance [k curry] [k warmth])
        [k pickles]      (stance [k pickles] [k warmth])
        [k pudding]      (stance [k pudding] [k warmth])
        [k bread]        (stance [k bread] [k warmth])
        [k cheese-food]  (stance [k cheese-food] [k warmth])))))
