## Identity of one attack kind. Domain data only: the visual side
## is an optional presenter resource (`AttackVisual` from
## `src/singleplayer/views/attacks`) referenced here by convention -
## the core never knows its type.
class_name AttackType extends Resource

## Presenter-layer `AttackVisual` resource that choreographs the attack.
## May be null: an attack without it simply has no animation.
@export var visual: AttackVisual

