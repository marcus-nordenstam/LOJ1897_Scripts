; ----------------------------------------------------------------------------
; classify-favourite-drink - the drink @self holds the warmest, once one is warm enough to be
; liked; none until then.
; ----------------------------------------------------------------------------

(think classify-favourite-drink
  (belief {@self like|adore|dislike|detest [k beer|porter|gin|whisky|claret|tea-drink|coffee|lemonade]}
    (effects
      (mint-argmax {@self favourite} k-favourite-warmth-min @nothing
        [k beer]      (stance [k beer] [k warmth])
        [k porter]    (stance [k porter] [k warmth])
        [k gin]       (stance [k gin] [k warmth])
        [k whisky]    (stance [k whisky] [k warmth])
        [k claret]    (stance [k claret] [k warmth])
        [k tea-drink] (stance [k tea-drink] [k warmth])
        [k coffee]    (stance [k coffee] [k warmth])
        [k lemonade]  (stance [k lemonade] [k warmth])))))
