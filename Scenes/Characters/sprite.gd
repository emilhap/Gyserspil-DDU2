extends Sprite2D
@onready var submarine: CharacterBody2D = $".."
@onready var hp_indicator: PointLight2D = $HP_Indicator

const SUBMARINE_1 = preload("uid://b0qucbjox5fyl")
const SUBMARINE_2 = preload("uid://0270d83rykdj")
const SUBMARINE_3 = preload("uid://yq7mf2tft01p")
const SUBMARINE_4 = preload("uid://dyqrpoj1ninly")


func update_sprite():
	if submarine.health == submarine.max_health:
		texture = SUBMARINE_1
		hp_indicator.color = "548700"
	if submarine.health < submarine.max_health*0.75:
		texture = SUBMARINE_2
		hp_indicator.color = "ab6100"
	if submarine.health < submarine.max_health*0.5:
		texture = SUBMARINE_3
		hp_indicator.color = "bc5200"
	if submarine.health < submarine.max_health*0.25:
		texture = SUBMARINE_4
		hp_indicator.color = "b92100"
