; How lit an outdoor place is by the clock where nothing else lights it, month by month (Jersey, mid-
; month, local time): from each row's hour and minute until the next row the light is its level, and
; before a month's first row it is that month's last. Dim is the forty minutes before sunrise and after
; sunset. An interior is lit.
(define-table daylight (fields month hour minute level)
  (record 1 7 25 dim)   (record 1 8 5 lit)   (record 1 16 45 dim)  (record 1 17 25 unlit)
  (record 2 6 55 dim)   (record 2 7 35 lit)   (record 2 17 30 dim)  (record 2 18 10 unlit)
  (record 3 6 0 dim)   (record 3 6 40 lit)   (record 3 18 15 dim)  (record 3 18 55 unlit)
  (record 4 5 0 dim)   (record 4 5 40 lit)   (record 4 19 5 dim)  (record 4 19 45 unlit)
  (record 5 4 15 dim)   (record 5 4 55 lit)   (record 5 19 50 dim)  (record 5 20 30 unlit)
  (record 6 3 50 dim)   (record 6 4 30 lit)   (record 6 20 20 dim)  (record 6 21 0 unlit)
  (record 7 4 5 dim)   (record 7 4 45 lit)   (record 7 20 15 dim)  (record 7 20 55 unlit)
  (record 8 4 45 dim)   (record 8 5 25 lit)   (record 8 19 30 dim)  (record 8 20 10 unlit)
  (record 9 5 35 dim)   (record 9 6 15 lit)   (record 9 18 25 dim)  (record 9 19 5 unlit)
  (record 10 6 20 dim)  (record 10 7 0 lit)  (record 10 17 20 dim) (record 10 18 0 unlit)
  (record 11 7 10 dim)  (record 11 7 50 lit)  (record 11 16 35 dim) (record 11 17 15 unlit)
  (record 12 7 40 dim)  (record 12 8 20 lit)  (record 12 16 15 dim) (record 12 16 55 unlit))
