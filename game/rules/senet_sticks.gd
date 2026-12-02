class_name SenetSticks
extends RefCounted
## Four two-sided throwing sticks. The throw is the number of marked sides
## showing, except that none showing counts as five.

const COUNT := 4
const MAX_THROW := 5
## PROBABILITY[n] is the chance of throwing n (index 0 is unused). A tree
## search can use this to weight its chance nodes.
const PROBABILITY: Array[float] = [0.0, 0.25, 0.375, 0.25, 0.0625, 0.0625]


## Returns COUNT values, each 0 or 1.
static func throw_sticks(rng: RandomNumberGenerator) -> Array[int]:
	var sticks: Array[int] = []
	for i in COUNT:
		sticks.append(rng.randi_range(0, 1))
	return sticks


## The throw shown by sticks: 1 to 5.
static func total(sticks: Array[int]) -> int:
	var marked := 0
	for value in sticks:
		marked += value
	return MAX_THROW if marked == 0 else marked
