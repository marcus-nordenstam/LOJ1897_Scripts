; ----------------------------------------------------------------------------
; classify-favourite-drink - the drink @self holds the warmest, once one is warm enough to be
; liked; none until then.
; ----------------------------------------------------------------------------

(think classify-favourite-drink
  (belief {@self like-feeling|dislike-feeling beer|porter|gin|whisky|claret|tea-drink|coffee|lemonade}
    (effects
      (mint-argmax {@self favourite} k-favourite-warmth-min @nothing
        beer      (stance beer warmth)
        porter    (stance porter warmth)
        gin       (stance gin warmth)
        whisky    (stance whisky warmth)
        claret    (stance claret warmth)
        tea-drink (stance tea-drink warmth)
        coffee    (stance coffee warmth)
        lemonade  (stance lemonade warmth)))))
