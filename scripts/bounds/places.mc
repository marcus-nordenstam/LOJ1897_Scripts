; ----------------------------------------------------------------------------
; The size of every space, structure, way and vehicle that has no asset of its own: width, height and
; depth halved, in metres, height up. An asset made for one of these kinds replaces its line here.
; ----------------------------------------------------------------------------

; Rooms, parts of rooms and a hiding place a man can stand in.
(define-bounds foyer (radii 2.0 1.5 2.0))
(define-bounds restaurant-dining-room (radii 5.0 1.6 4.0))
(define-bounds auditorium (radii 10.0 4.0 15.0))
(define-bounds bar-back (radii 2.5 1.5 0.5))
(define-bounds stage (radii 4.0 0.5 3.0))
(define-bounds secret-chamber (radii 1.0 1.2 1.0))

; Open ground and land.
(define-bounds garden (radii 10.0 2.0 10.0))
(define-bounds field (radii 50.0 2.0 50.0))
(define-bounds park (radii 50.0 2.0 50.0))
(define-bounds meadow (radii 60.0 2.0 60.0))
(define-bounds forest (radii 200.0 10.0 200.0))
(define-bounds moor (radii 300.0 5.0 300.0))
(define-bounds bluff (radii 30.0 10.0 30.0))
(define-bounds cliff (radii 50.0 20.0 10.0))
(define-bounds district (radii 300.0 20.0 300.0))
(define-bounds town (radii 1000.0 50.0 1000.0))
(define-bounds crown-dependency (radii 5000.0 200.0 5000.0))
(define-bounds country (radii 50000.0 500.0 50000.0))

; Buildings, structures and their fabric.
(define-bounds athletic-clubhouse (radii 10.0 5.0 8.0))
(define-bounds social-clubhouse (radii 10.0 6.0 8.0))
(define-bounds restaurant-building (radii 8.0 5.0 8.0))
(define-bounds hotel-building (radii 12.0 10.0 10.0))
(define-bounds theatre-building (radii 15.0 10.0 20.0))
(define-bounds library-building (radii 12.0 7.0 10.0))
(define-bounds meeting-hall-building (radii 10.0 6.0 12.0))
(define-bounds sports-ground-building (radii 8.0 4.0 6.0))
(define-bounds chapel (radii 5.0 6.0 8.0))
(define-bounds racing-grounds (radii 150.0 3.0 80.0))
(define-bounds cricket-grounds (radii 70.0 3.0 70.0))
(define-bounds pier (radii 5.0 1.0 40.0))
(define-bounds suspension-bridge (radii 5.0 20.0 100.0))
(define-bounds trail (radii 1.0 0.5 50.0))
(define-bounds wall (radii 2.5 1.5 0.15))
(define-bounds door-leaf (radii 0.45 1.0 0.025))
(define-bounds double-door (radii 0.9 1.1 0.03))

; Vehicles.
(define-bounds wagon (radii 1.0 1.0 2.5))
(define-bounds train-car (radii 1.5 2.0 9.0))
(define-bounds ship (radii 6.0 8.0 30.0))

; Points the world marks.
(define-bounds waypoint (radius 0.25))
(define-bounds spawnpoint (radius 0.25))
