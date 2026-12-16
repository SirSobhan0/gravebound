extends Node

# Lower value = higher target priority for minions and the F sacrifice.
const PRIORITY: Dictionary = {
	"boss": 0,
	"elite": 1,
	"charger": 2,
	"orbiter": 3,
	"tank": 4,
	"melee": 5,
	"ranged": 6,
}

# Priority tier for a given enemy node.
func priority_of(enemy: Node) -> int:
	if enemy.is_in_group("boss"):
		return 0
	if enemy.has_meta("elite"):
		return 1
	var kind: String = enemy.kind
	match kind:
		"charger": return 2
		"orbiter": return 3
		"tank": return 4
		"melee": return 5
		"ranged": return 6
		_: return 7
