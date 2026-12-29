; ----------------------------------------------------------------------------
; classify-favourite-reading - the kind of book @self holds the warmest, once one is warm enough
; to be liked; none until then.
; ----------------------------------------------------------------------------

(think classify-favourite-reading
  (belief {@self like-feeling|dislike-feeling sermon-book|romance-novel|adventure-novel|detective-novel|scientific-romance|penny-dreadful|poetry-book|almanac}
    (effects
      (mint-argmax {@self favourite} k-favourite-warmth-min @nothing
        sermon-book        (stance sermon-book warmth)
        romance-novel      (stance romance-novel warmth)
        adventure-novel    (stance adventure-novel warmth)
        detective-novel    (stance detective-novel warmth)
        scientific-romance (stance scientific-romance warmth)
        penny-dreadful     (stance penny-dreadful warmth)
        poetry-book        (stance poetry-book warmth)
        almanac            (stance almanac warmth)))))
