; ----------------------------------------------------------------------------
; compose-face-driver (driver) - EXPRESS's one proposer (face_and_feeling 4.4): a presented man holds
; on his face what he shows between lines (shown-feelings), and a feeling changing band gives him a
; new face. Nothing else bids for the face.
; ----------------------------------------------------------------------------

(driver compose-face-driver
  (lod presented)
  (belief {@self isa [k human]}
    (bind (shown-feelings) ?shown)
    ; A fired driver keeps the face it bound, so the gate falls once that face is out of date.
    (when (and (substantial ?shown) (eq ?shown (shown-feelings))))
    (declare-utility unbeatable)
    (effects (maintain-proposal {@self EXPRESS ?shown}))))
