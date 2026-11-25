extends Sprite2D
@onready var submarine: CharacterBody2D = $".."
@onready var hp_indicator: PointLight2D = $HP_Indicator

const SUBMARINE_1 = preload("uid://b0qucbjox5fyl")
const SUBMARINE_2 = preload("uid://0270d83rykdj")
const SUBMARINE_3 = preload("uid://yq7mf2tft01p")
const SUBMARINE_4 = preload("uid://dyqrpoj1ninly")




func update_sprite():
	if submarine.health == 4:
		texture = SUBMARINE_1
		hp_indicator.color = "548700"
	if submarine.health == 3:
		texture = SUBMARINE_2
		hp_indicator.color = "ab6100"
	if submarine.health == 2:
		texture = SUBMARINE_3
		hp_indicator.color = "bc5200"
	if submarine.health == 1:
		texture = SUBMARINE_4
		hp_indicator.color = "b92100"
