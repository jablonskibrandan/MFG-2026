extends Node

enum ACCURACY {
	MISS,
	OK,
	GOOD,
	PERFECT
}

var accuracy_precision = {
	[ACCURACY.PERFECT]: 0.1,
	[ACCURACY.GOOD]: 0.25,
	[ACCURACY.OK]: 0.5,
}
