; ----------------------------------------------------------------------------
; find-person ?person [?place] - come to know where ?person is. Given ?place, a building or a unit,
; he wanders it until he knows ?person is there, whatever older sight of him says; else he wanders, in turn, the places he would find him: the premises he last saw
; him in, his home, his workplace, the house at his address. Knowing his box or his space again
; concludes it; a place searched without sight of him, or one he cannot get into, is struck off,
; and none left fails it. The player is found at once by a man who owes a crime report: he always
; knows where the player is. Preparation: finding the man is never what a task toward him was for.
; ----------------------------------------------------------------------------

(task {@self find-person ?person ?place}:?find-person
  (belief-timeout 2 h)
  (tar [k human] @object)
  (aux ?)
  (flags preparatory)
  (success-cond (or (and (substantial ?place) (within-place ?person ?place))
                    (and (unsubstantial ?place) (placed ?person))))
  (preemptive-or
    (try (when (substantial (any {@self obligation {@self report-crime ?} ?}))
               (substantial (any {?person game-role [k player]})))
         (effects (observe /omniscient (the-player))))
    (try (belief (substantial ?place) (not (premises-searched ?place ?find-person))
           (effects (maintain-proposal {@self wander ?place} /tolerate-fail))))
    (try (belief (substantial ?place)
           (effects (set-outcome ?find-person /fail))))
    (try (role ?seen (spatial ?person space /most-recent-memory)
           (when (place-holding ?seen): ?last
                 (substantial ?last)
                 (not (premises-searched ?last ?find-person)))
           (effects (maintain-proposal {@self wander ?last} /tolerate-fail))))
    (try (role ?home {?person home ?home}
                     (perceived ?home)
                     (one-premises ?home)
                     (not (premises-searched ?home ?find-person))
           (effects (maintain-proposal {@self wander ?home} /tolerate-fail))))
    (try (role ?job {?person job ?job}
           (role ?org {?job org ?org}
             (role ?wp {?org workplace ?wp}
               (when (place-holding ?wp): ?work
                     (substantial ?work)
                     (perceived ?work)
                     (not (premises-searched ?work ?find-person)))
               (effects (maintain-proposal {@self wander ?work} /tolerate-fail))))))
    (try (belief (substantial (what-seen-house ?person))
                     (one-premises (what-seen-house ?person))
                     (not (premises-searched (what-seen-house ?person) ?find-person))
           (effects (maintain-proposal {@self wander (what-seen-house ?person)} /tolerate-fail))))
    (try (effects (set-outcome ?find-person /fail)))))
