; How lit an outdoor place is by the clock where nothing else lights it, month by month (Jersey, mid-
; month, local time): from each row's hour and minute until the next row the light is its level, and
; before a month's first row it is that month's last. Dim is the forty minutes before sunrise and after
; sunset. An interior is lit.
(define-table daylight (fields month hour minute level)
  (record 1 7 25 [k dim])   (record 1 8 5 [k lit])   (record 1 16 45 [k dim])  (record 1 17 25 [k unlit])
  (record 2 6 55 [k dim])   (record 2 7 35 [k lit])   (record 2 17 30 [k dim])  (record 2 18 10 [k unlit])
  (record 3 6 0 [k dim])   (record 3 6 40 [k lit])   (record 3 18 15 [k dim])  (record 3 18 55 [k unlit])
  (record 4 5 0 [k dim])   (record 4 5 40 [k lit])   (record 4 19 5 [k dim])  (record 4 19 45 [k unlit])
  (record 5 4 15 [k dim])   (record 5 4 55 [k lit])   (record 5 19 50 [k dim])  (record 5 20 30 [k unlit])
  (record 6 3 50 [k dim])   (record 6 4 30 [k lit])   (record 6 20 20 [k dim])  (record 6 21 0 [k unlit])
  (record 7 4 5 [k dim])   (record 7 4 45 [k lit])   (record 7 20 15 [k dim])  (record 7 20 55 [k unlit])
  (record 8 4 45 [k dim])   (record 8 5 25 [k lit])   (record 8 19 30 [k dim])  (record 8 20 10 [k unlit])
  (record 9 5 35 [k dim])   (record 9 6 15 [k lit])   (record 9 18 25 [k dim])  (record 9 19 5 [k unlit])
  (record 10 6 20 [k dim])  (record 10 7 0 [k lit])  (record 10 17 20 [k dim]) (record 10 18 0 [k unlit])
  (record 11 7 10 [k dim])  (record 11 7 50 [k lit])  (record 11 16 35 [k dim]) (record 11 17 15 [k unlit])
  (record 12 7 40 [k dim])  (record 12 8 20 [k lit])  (record 12 16 15 [k dim]) (record 12 16 55 [k unlit]))
