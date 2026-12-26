; ----------------------------------------------------------------------------
; family-by-marriage (reflex) - a couple @self holds married are spouses in one family: the
; husband's, the wife's merged into it (funcs/family.mc).
; ----------------------------------------------------------------------------

(reflex {?partner spouse ?other /ever}:?spouse
  (on born)
  (effects (wed-families (husband-in ?spouse) (wife-in ?spouse))))
