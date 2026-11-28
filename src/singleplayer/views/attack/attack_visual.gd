## Contract of a coded attack animation. Lives in the presenter layer
## and is referenced from `AttackType.visual` as a plain `Resource`.
## Implementations compose the instrument methods of the views
## (`lunge`, `flash`, `pop_number`, `shake`, `fx_bullet`) into a
## sequence. `play` is fire-and-forget: after every `stage.delay()`
## the coroutine must check the returned bool and bail out.
@abstract
class_name AttackVisual extends Resource


#region contract

## Performs the attack on the given stage. Never awaited by the
## presenter; the animation length should stay inside the answer
## result pause of `BattleScreen` (about 1.2 seconds).
@abstract
func play(stage: AttackStage) -> void

#endregion
