; ----------------------------------------------------------------------------
; provisioning - keeping the household LARDER stocked. The larder is THE
; KITCHEN (every inhabited home has one - world-gen aborts otherwise), and the
; one cook its household's board names owns the errand (thinks/household-cook-think.mc).
;
; THE ERRAND, STOPGAPPED: the shopping errand - to the shop he knows sells provisions
; (tasks/provision-task.mc), the basket carried home by provision-rearm (tasks/carry-home-task.mc)
; - is not built out yet, so want-provisions sends the cook to his own kitchen, where the basket
; he would have bought appears (tasks/stock-larder-task.mc, actions/STOCK-LARDER.mc).
; ----------------------------------------------------------------------------

(include "../../macros/tunables.mc")
(include "../../macros/collection-macros.mc")

; ---- the pressure: the kitchen larder is low --------------------------------
; The kitchen resolves from the cook's own spatial index of the home.

(driver want-provisions-driver
  (role ?household [k household] {@self member-of ?household} <what-cooked-for-household @self>
    (role ?home {@self home ?home}
                (spatial ?home room [k kitchen]): ?kitchen
      (when (< (believed-pile-count ?kitchen [k food]) (larder_low_water)))
      (declare-utility duty)
      (effects (maintain-proposal {@self stock-larder ?kitchen} /quit-trying-on-fail)))))

; ---- the delivery drive ------------------------------------------------------
; Laden with food: carry it home to the kitchen (tasks/carry-home-task.mc). 900 on the road
; outbids the provision pull the moment the basket is in hand; 1000 once standing in the
; kitchen - the put-down takes a minute and nobody beds down still holding the shopping.

(driver provision-rearm-driver
  (role ?home {@self home ?home}
              (spatial ?home room [k kitchen]): ?kitchen
    (when (> (held-pile-count @self [k food]) 0))
    (declare-utility duty (flip (spatial @self space ?kitchen) 1000 900))
    (effects (maintain-proposal {@self carry-home [k food] ?kitchen} /quit-trying-on-fail))))
