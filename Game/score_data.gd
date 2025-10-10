class_name ScoreData extends Node

var file_path: String = "res://Data/bestscore.txt"

func read_best_score() -> String:
	var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	var content: String = file.get_as_text()
	file.close()
	return content
	
func write_best_score(score: int) -> void:
	var file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	file.store_string(str(score))
	file.close()
