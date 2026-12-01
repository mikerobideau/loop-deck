class_name BossFactoryGlobal
extends Node

var MinusOneHandSizeBoss = preload("res://data/boss/minus_one_hand_size.tres")
var BossScene = preload("res://component/boss/boss.tscn")

func create_boss() -> Boss:
	var data = MinusOneHandSizeBoss
	var boss = BossScene.instantiate()
	boss.data = data
	return boss
