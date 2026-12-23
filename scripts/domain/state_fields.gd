class_name StateFields
extends RefCounted
## Chaque objet fournit ses clés stables et les types attendus. La vérification
## précède toute affectation. Les clés supplémentaires restent compatibles.

static func accepts(data: Variant, expected: Dictionary) -> bool:
	if not data is Dictionary:
		return false
	for key in expected:
		if not data.has(key) or typeof(data[key]) != typeof(expected[key]):
			return false
		if expected[key] is Dictionary and not expected[key].is_same_typed(data[key]):
			return false
		if expected[key] is Array and not expected[key].is_same_typed(data[key]):
			return false
	return true
