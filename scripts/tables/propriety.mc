; ----------------------------------------------------------------------------
; propriety - how unfitting an act is in a setting: 0 where it is done, 1 where it is never done
; (funcs/act-utility.mc, impropriety). A setting is what @self is in now: the kind of building he
; stands in, the kind of occasion held here today, his work (at-work: the workplace of an org he
; holds a job at), and an officer of the law in the talk he is in ([k law-officer]). The worst row
; any setting here matches decides; the `_` row of the act where none does. An act with no row is
; fitting everywhere.
; ----------------------------------------------------------------------------

(define-table propriety (fields act setting unfitting)
  (record get-acquainted _                  1.0)
  (record get-acquainted pub-building   0.0)
  (record get-acquainted dinner-party   0.0)
  (record get-acquainted wedding        0.0)
  (record get-acquainted engagement-party 0.0)
  (record get-acquainted birthday-party 0.0)
  (record get-acquainted at-work            0.0)
  (record get-acquainted law-officer    1.0))
