; ----------------------------------------------------------------------------
; steal ?victim ?kind - take an instance of ?kind WITHOUT paying, when unwatched. The crime
; twin of buy: same source-walk (to a shop that stocks the kind), but the grip is
; gated on (nobody-watching) - a snatch waits for the shelf to be unobserved - and no
; coin changes hands. ?victim is the one robbed as the thief knows him: @unknown for a shop
; whose owner he does not know. The owner who discovers the loss, is told of it or sees it
; holds his own copy, {?thief steal @self ?kind}. The ended {@self steal ?victim ?kind} belief
; IS the deed memory (act/state doctrine) - no fiat record. A shop is known: the acquire driver
; searches for one first.
; ----------------------------------------------------------------------------

(include "../../macros/acquisition-macros.mc")

(task {@self steal ?victim ?kind}:?steal
  (salient)
  (salient-after 2 h)
  (salient-around 100 1 h)
  (belief-timeout 15 min)
  (obs)
  (track-skill-level [k illicit])
  (tar ?)
  (aux ?)
  (construed-act appropriation-act wrong-act suffer-loss-act) (theme thief-to) (contradicts property)
  (facets reportable_crime blackmailable)
  (and
    ; not at a source -> head to a shop @self KNOWS that stocks the kind.
    (try
      (role ?shop [k shop] (not (spatial @self building ?shop))
                    (select (score (near @self ?shop)) (policy roulette unknown-last))
        (when (empty (spatial @self hold ?kind)))
        (declare-utility fallback)
        (effects (maintain-proposal {@self enter-building ?shop}))))
    ; at a source, unwatched -> take a shelf item of the kind (the guarded snatch).
    (try
      (role ?loot (spatial (spatial @self space) contents) (is-a ?loot ?kind) (claimable ?loot)
                  -{@self take ?loot /fail /caused_by ?steal} (select (policy first-match))
        (when (and (empty (spatial @self hold ?kind))
                   (is-a (spatial @self building) [k shop])
                   (= (count (spatial (spatial @self space) contents [k human])) 1)))
        (effects (maintain-proposal {@self take ?loot} /tolerate-fail))))
    ; concluded: the loot is in hand /caused_by this pursuit -> crime row + succ.
    (try
      (belief {@self take ? /succ /caused_by ?steal}
        (when (and (not (empty (spatial @self hold ?kind)))
                   (is-a (spatial @self building): ?shop [k shop])))
        (effects
          (any {?shopkeeper own ?shop})
          (record-crime @self ?shopkeeper opportunist_theft steal ?kind @u)
          (set-outcome ?steal /succ))))))
