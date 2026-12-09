; The air's temperature out of doors on Jersey, in degrees Celsius: each month's mean daily low and
; high, as near as the island's climate tables give them.
(define-table temperature_month (fields month low high)
  (record 1 4.5 8.5)    (record 2 4.0 8.5)    (record 3 5.0 10.5)   (record 4 6.5 13.0)
  (record 5 9.5 16.0)   (record 6 12.0 19.0)  (record 7 14.0 21.0)  (record 8 14.5 21.0)
  (record 9 13.0 19.0)  (record 10 10.5 15.5) (record 11 7.5 12.0)  (record 12 5.5 9.5))

; Where each hour stands between the day's low and its high: 0 at the coldest, before dawn, and 1 at
; the warmest, in the middle of the afternoon.
(define-table temperature_hour (fields hour warmth)
  (record 0 0.22)  (record 1 0.16)  (record 2 0.11)  (record 3 0.06)  (record 4 0.02)  (record 5 0.0)
  (record 6 0.03)  (record 7 0.10)  (record 8 0.21)  (record 9 0.35)  (record 10 0.50) (record 11 0.65)
  (record 12 0.79) (record 13 0.90) (record 14 0.97) (record 15 1.0)  (record 16 0.97) (record 17 0.90)
  (record 18 0.79) (record 19 0.65) (record 20 0.52) (record 21 0.41) (record 22 0.33) (record 23 0.27))

; The degrees the rain and the wind a region holds take off its air, by their strength. A strength no
; row names takes none.
(define-table rain_chill (fields strength degrees)
  (record [k light] 0.5)
  (record [k medium-strength] 1.5)
  (record [k heavy] 2.5))

(define-table wind_chill (fields strength degrees)
  (record [k light] 0.5)
  (record [k medium-strength] 1.5)
  (record [k heavy] 3.0))
