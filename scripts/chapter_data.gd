extends RefCounted
# Original campaign content, field notes, dialogue, objective placement and unlock tuning.
static func chapter(index: int) -> Dictionary:
	return CHAPTERS[clampi(index,0,CHAPTERS.size()-1)].duplicate(true)
	
static func item_position(index: int, item: int) -> Vector3:
		var p: Array = CHAPTERS[index].items_locations[item]
		return Vector3(p[0],p[1],p[2])
		
static func enemy_position(index: int, item: int) -> Vector3:
			var p: Array = CHAPTERS[index].enemy_locations[item]
			return Vector3(p[0],p[1],p[2])
			
static func objective_count(index: int) -> int:
				var row: Dictionary = CHAPTERS[index]
				return row.items + row.foes + (1 if row.boss else 0)
				
static func summary(index: int) -> String:
					var row: Dictionary = CHAPTERS[index]
					return "%s  %d recoverables  %d guardians" % [row.zone,row.items,row.foes + (1 if row.boss else 0)]
					
					const CHAPTERS = [
						{
							"title": "The Signnal Below",
							"zone": "Rainline Station",
							"style": "station",
							"guide": "Mina Vale",
							"intro": "A signal from the abandoned tracks woke something inside you. Recover its three fragments before the district closes.",
							"outro": "The fragments react to your pulse. Mina notices that the city lights flicker when you breathe.",
							"item": "Signal fragment",
							"items": 3,
							"foes": 0,
							"boss": false,
							"color": "#426d91",
							"ability": 0,
							"summary": "Investigate the vanished night train",
							"discovery": "The tracks carried a frequency nobody authorized",
							"resolution": "The signal cabinet shows a pulse at 03 seconds per cycle",
							"briefing_lines": [
								{
									"speaker": "Mina Vale",
									"text": "I followed the sound through the old service tunnels.",
									"tone": "urgent"
									},
									{
										"speaker": "Mina Vale",
										"text": "The fragments are part of a network. Keep them together.",
										"tone": "practical"
										},
										{
											"speaker": "Mina Vale",
											"text": "We can learn what this power wants without giving in to it.",
											"tone": "hopeful"
											}
											],
											"collectible_clues": [
												{
													"title": "Train timetable",
													"text": "Investigate the vanished night train",
													"index": 0
													},
													{
														"ti
