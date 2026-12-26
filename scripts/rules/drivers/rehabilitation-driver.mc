; ----------------------------------------------------------------------------
; rehabilitation-driver - a DISREPUTABLE man's second pull toward church: not piety but the wish to
; restore standing. It raises the same attend-church-service task the worship drives do, on
; a 15-day itch; the sources sum on the one proposal, and one service relieves them all,
; since every drive ramps with days since the last {@self WORSHIP}. Like the others it goes to a
; service of his church, from the hour before it begins.
;
; The payoff needs no wiring: the services feed classify-self-piety, piety feeds the respectability
; band, so the more a disreputable man attends the more respectable he becomes. The scandalous
; are not cast: already ostracised, a church visit cannot lift them in one pass.
; ----------------------------------------------------------------------------

(driver rehabilitation-driver
  (cooldown 15 d try-until-succ)
  (belief {@self isa human, condition alive}
              {@self age-band youth|young-adult|middle-aged|mature|elderly}
              {@self repute disreputable}
    (role ?church ^church-org {@self member-of ?church}
      (bind (every {?church service-hours ?}).target ?services)
      (bind (last-of <{@self WORSHIP /succ /ever}>:@o) ?last-worship)
      (when (substantial (service-due ?services))
            (>= (days-since ?last-worship) 15))
      (declare-utility idle (* 10 (min (* (days-since ?last-worship) 2) 40)))
      (effects (maintain-proposal {@self attend-church-service})))))
