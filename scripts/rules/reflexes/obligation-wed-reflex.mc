; A wedding he owed is discharged once he is married to his partner, however the vow reached him.
(reflex {@self spouse ?partner}
  (belief {@self obligation {@self wed ?partner} ?})
  (effects
    (end-belief {@self obligation {@self wed ?partner} ?})))
