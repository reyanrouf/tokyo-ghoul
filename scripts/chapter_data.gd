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
										"tiitle": "Train timetable",
										"text": "Investigate the vanished night train",
										"index": 0
										},
										{
											"title": "Abandoned ticket booth",
											"text": "The tracks carried a frequency nobody authorized",
											"index": 1
											},
											{
												"title": "Rain shelter",
												"text": "The signal cabinet shows a pulse at 03 seconds per cycle",
												"index": 2
												},
												{
													"title": "Track inspection hatch",
													"text": "Investigate the vanished night train",
													"index": 3
													},
													{
														"title": "Signal cabinet",
														"text": "The tracks carried a frequency nobody authorized",
														"index": 4
														}
														],
														"field_notes": [
															{
																"heading": "Tactical note",
																"text": "Follow the cyan guide and recover the glowing signal fragments."
																},
																{
																	"heading": "Ability",
																	"text": "Movement and interaction"
																	},
																	{
																		"heading": "Objective",
																		"text": "Investigate the vanished night train"
																		},
																		{
																			"heading": "Evidence",
																			"text": "The tracks carried a frequency nobody authorized"
																			}
																			],
																			"time_target": 130.0,
																			"health_target": 80,
																			"reward": 100,
																			"weather": "rain",
																			"checkpoint_title": "Rainline Station relay",
																			"reward_label": "Rainline Station cleared",
																			"danger": 1,
																			"guide_location": [
																				0.0,
																				0.0,
																				20.0
																				],
																				"items_locations": [
																					[
																						-7.0,
																						0.0,
																						12.0
																						],
																						[
																							7.0,
																							0.0,
																							4.0
																							],
																							[
																								-7.0,
																								0.0,
																								-5.0
																								]
																								],
																								"enemy_locations": []
																								},
																								{
																									"title": "A City in Hiding",
																									"zone": "Glassmarket",
																									"style": "market",
																									"guide": "Ivo Strand",
																									"intro": "The night traders have disappeared. Find their sealed supply cases and help the remaining courier escape.",
																									"outro": "Ivo reveals a hidden route into the city archives. Someone is tracking every person affected by the signal.",
																									"item": "Supply case",
																									"items": 3,
																									"foes": 2,
																									"boss": false,
																									"color": "#d88d50",
																									"ability": 1,
																									"summary": "Recover supplies without losing the courier",
																									"discovery": "The market vendors organized a discreet escape route",
																									"resolution": "The missing deliveries were redirected by the Directorate",
																									"briefing_lines": [
																										{
																											"speaker": "Ivo Strand",
																											"text": "The market needs a safe route more than another fight.",
																											"tone": "urgent"
																											},
																											{
																												"speaker": "Ivo Strand",
																												"text": "Look for the seals on the supply cases.",
																												"tone": "practical"
																												},
																												{
																													"speaker": "Ivo Strand",
																													"text": "Take the cargo route once the guardians are gone.",
																													"tone": "hopeful"
																													}
																													],
																													"collectible_clues": [
																														{
																															"title": "Vendor ledger",
																															"text": "Recover supplies without losing the courier",
																															"index": 0
																															},
																															{
																																"title": "Courier case",
																																"text": "The market vendors organized a discreet escape route",
																																"index": 1
																																},
																																{
																																					
																																	"title": "Lantern rack",
																																	"text": "The missing deliveries were redirected by the Directorate",
																																	"index": 2
																																	},
																																	{
																																		"title": "Shutter controls",
																																		"text": "Recover supplies without losing the courier",
																																		"index": 3
																																		},
																																		{
																																			"title": "Community radio",
																																			"text": "The market vendors organized a discreet escape route",
																																			"index": 4
																																			}
																																			],
																																			"field_notes": [
																																				{
																																					"heading": "Tactical note",
																																					"text": "Use cover near the side structures and keep the central corridor clear."
																																					},
																																					{
																																						"heading": "Ability",
																																						"text": "Attack and dodge"
																																						},
																																						{
																																							"heading": "Objective",
																																							"text": "Recover supplies without losing the courier"
																																							},
																																							{
																																								"heading": "Evidence",
																																								"text": "The market vendors organized a discreet escape route"
																																								}
																																								],
																																								"time_target": 152.0,
																																								"health_target": 77,
																																								"reward": 140,
																																								"weather": "haze",
																																								"checkpoint_title": "Glassmarket relay",CHAPTERS"reward_label": "Glassmarket cleared",
																																								"danger": 1,
																																								"guide_location": [
																																									0.0,
																																									0.0,
																																									20.0
																																									],
																																									"items_locations": [
																																										[
																																											-7.0,
																																											0.0,
																																											12.0
																																											],
																																											[
																																												7.0,CHAPTERS0.0,
																																												4.0
																																												],
																																												[
																																													-7.0,CHAPTERS0.0,
																																													-5.0
																																													]
																																													],
																																													"enemy_locations": [
																																														[
																																															5.0,
																																															0.0,
																																															10.0
																																															],
																																															[
																																																-5.0,CHAPTERS0.0,
																																																2.0
																																																]
																																																]
																																																},
																																																{
																																																	"title": "The Silent Current",CHAPTERS"zone": "Floodgate Works",
																																																	"style": "canal",
																																																	"guide": "Mina Vale",
																																																	"intro": "The city floodgates are locked. Recover the control cells and clear the sentinels guarding the pumps.",
																																																	"outro": "Water flows again. You hear a second voice coming from the recovered cells.",
																																																	"item": "Control cell",
																																																	"items": 3,
																																																	"foes": 3,
																																																	"boss": false,
																																																	"color": "#398c88",
																																																	"ability": 1,
																																																	"summary": "Restore the flood controls",
																																																	"discovery": "A locked floodgate could strand the whole neighborhood",
																																																	"resolution": "The pressure sensors reveal an artificial interference",
																																																	"briefing_lines": [
																																																		{
																																																			"speaker": "Mina Vale",
																																																			"text": "Keep clear of the outer conduits while the pressure rises.",
																																																			"tone": "urgent"
																																																			},
																																																			{
																																																				"speaker": "Mina Vale",CHAPTERS"text": "Each recovered cell gives the control system a stable reading.",
																																																				"tone": "practical"
																																																				},
																																																				{
																																																					"speaker": "Mina Vale",CHAPTERS"text": "The water needs time to settle after the pumps restart.",
																																																					"tone": "hopeful"
																																																					}
																																																					],
																																																					"collectible_clues": [
																																																						{
																																																							"title": "Pump control",
																																																							"text": "Restore the flood controls",
																																																							"index": 0
																																																							},
																																																							{
																																																								"title": "Intake grate",CHAPTERS"text": "A locked floodgate could strand the whole neighborhood",
																																																								"index": 1
																																																								},
																																																								{
																																																									"title": "Valve log",CHAPTERS"text": "The pressure sensors reveal an artificial interference",
																																																									"index": 2
																																																									},
																																																									{
																																																										"title": "Pressure dial",CHAPTERS"text": "Restore the flood controls",
																																																										"index": 3
																																																										},
																																																										{
																																																											"title": "Overflow sensor",CHAPTERS"text": "A locked floodgate could strand the whole neighborhood",
																																																											"index": 4
																																																											}
																																																											],
																																																											"field_notes": [
																																																												{
																																																													"heading": "Tactical note",
																																																													"text": "Use cover near the side structures and keep the central corridor clear."
																																																													},
																																																													{
																																																														"heading": "Ability",CHAPTERS"text": "Attack and dodge"
																																																														},
																																																														{
																																																															"heading": "Objective",CHAPTERS"text": "Restore the flood controls"
																																																															},
																																																															{
																																																																"heading": "Evidence",CHAPTERS"text": "A locked floodgate could strand the whole neighborhood"
																																																																}
																																																																],
																																																																"time_target": 174.0,
																																																																"health_target": 74,
																																																																"reward": 180,
																																																																"weather": "mist",
																																																																"checkpoint_title": "Floodgate Works relay",
																																																																"reward_label": "Floodgate Works cleared",
																																																																"danger": 1,
																																																																"guide_location": [
																																																																	0.0,
																																																																	0.0,
																																																																	20.0
																																																																	],
																																																																	"items_locations": [
																																																																		[
																																																																			-7.0,
																																																																			0.0,
																																																																			12.0
																																																																			],
																																																																			[
																																																																				7.0,CHAPTERS0.0,
																																																																				4.0
																																																																				],
																																																																				[
																																																																					-7.0,CHAPTERS0.0,
																																																																					-5.0
																																																																					]
																																																																					],
																																																																					"enemy_locations": [
																																																																						[
																																																																							5.0,
																																																																							0.0,
																																																																							10.0
																																																																							],
																																																																							[
																																																																								-5.0,CHAPTERS0.0,
																																																																								2.0
																																																																								],
																																																																								[
																																																																									5.0,CHAPTERS0.0,
																																																																									-7.0
																																																																									]
																																																																									]
																																																																									},
																																																																									{
																																																																										"title": "Archive of Ash",CHAPTERS"zone": "Civic Archive",
																																																																										"style": "archive",
																																																																										"guide": "Dr. Sorin Voss",
																																																																										"intro": "These records document the signal before it reached you. Retrieve them while the archive's security system searches for intruders.",
																																																																										"outro": "The records contain a name: the Lucent Directorate. Their project was never meant to reach the public.",
																																																																										"item": "Archive drive",
																																																																										"items": 4,
																																																																										"foes": 3,
																																																																										"boss": true,
																																																																										"color": "#9a765a",
																																																																										"ability": 2,
																																																																										"summary": "Expose the origin of the signal",
																																																																										"discovery": "The oldest records contradict the official story",
																																																																										"resolution": "Three researchers signed the original containment plan",
																																																																										"briefing_lines": [
																																																																											{
																																																																												"speaker": "Dr. Sorin Voss",
																																																																												"text": "I catalogued these records before the Directorate locked the building.",
																																																																												"tone": "urgent"
																																																																												},
																																																																												{
																																																																													"speaker": "Dr. Sorin Voss",CHAPTERS"text": "The drives are the only complete copies.",
																																																																													"tone": "practical"
																																																																													},
																																																																													{
																																																																														"speaker": "Dr. Sorin Voss",CHAPTERS"text": "The first guardian knows how to read the resonance.",
																																																																														"tone": "hopeful"
																																																																														}
																																																																														],
																																																																														"collectible_clues": [
																																																																															{
																																																																																"title": "Research index",
																																																																																"text": "Expose the origin of the signal",
																																																																																"index": 0
																																																																																},
																																																																																{
																																																																																	"title": "Sealed transcript",CHAPTERS"text": "The oldest records contradict the official story",
																																																																																	"index": 1
																																																																																	},
																																																																																	{
																																																																																		"title": "Security terminal",CHAPTERS"text": "Three researchers signed the original containment plan",
																																																																																		"index": 2
																																																																																		},
																																																																																		{
																																																																																			"title": "Evidence locker",CHAPTERS"text": "Expose the origin of the signal",
																																																																																			"index": 3
																																																																																			},
																																																																																			{
																																																																																				"title": "Reading desk",CHAPTERS"text": "The oldest records contradict the official story",
																																																																																				"index": 4
																																																																																				}
																																																																																				],
																																																																																				"field_notes": [
																																																																																					{
																																																																																						"heading": "Tactical note",
																																																																																						"text": "Use cover near the side structures and keep the central corridor clear."
																																																																																						},
																																																																																						{
																																																																																							"heading": "Ability",CHAPTERS"text": "Surge and combos"
																																																																																							},
																																																																																							{
																																																																																								"heading": "Objective",CHAPTERS"text": "Expose the origin of the signal"
																																																																																								},
																																																																																								{
																																																																																									"heading": "Evidence",CHAPTERS"text": "The oldest records contradict the official story"
																																																																																									}
																																																																																									],
																																																																																									"time_target": 196.0,
																																																																																									"health_target": 71,
																																																																																									"reward": 220,
																																																																																									"weather": "dust",
																																																																																									"checkpoint_title": "Civic Archive relay",
																																																																																									"reward_label": "Civic Archive cleared",
																																																																																									"danger": 2,
																																																																																									"guide_location": [
																																																																																										0.0,
																																																																																										0.0,
																																																																																										20.0
																																																																																										],
																																																																																										"items_locations": [
																																																																																											[
																																																																																												-7.0,
																																																																																												0.0,
																																																																																												12.0
																																																																																												],
																																																																																												[
																																																																																													7.0,CHAPTERS0.0,
																																																																																													4.0
																																																																																													],
																																																																																													[
																																																																																														-7.0,CHAPTERS0.0,
																																																																																														-5.0
																																																																																														],
																																																																																														[
																																																																																															7.0,
																																																																																															0.0,
																																																																																															-14.0
																																																																																															]
																																																																																															],
																																																																																															"enemy_locations": [
																																																																																																[
																																																																																																	5.0,
																																																																																																	0.0,
																																																																																																	10.0
																																																																																																	],
																																																																																																	[
																																																																																																		-5.0,
																																																																																																		0.0,
																																																																																																		2.0
																																																																																																		],
																																																																																																		[
																																																																																																			5.0
																																																																																																			0.0,
																																																																																																			-7.0
																																																																																																			]
																																																																																																			]
																																																																																																			},
																																																																																																			{
																																																																																																				"title": "Above the Storm",
																																																																																																				"zone": "Spire Rooftops",
																																																																																																				"style": "roof",
																																																																																																				"guide": "Ivo Strand",
																																																																																																				"intro": "The Directorate is broadcasting false emergency messages. Gather the relay keys and disable its flying patrol.",
																																																																																																				"outro": "The broadcast goes quiet. Across the skyline, dozens of hidden transmitters switch on.",
																																																																																																				"item": "Relay key",
																																																																																																				"items": 3,
																																																																																																				"foes": 4,
																																																																																																				"boss": false,
																																																																																																				"color": "#788ecb",
																																																																																																				"ability": 2,
																																																																																																				"summary": "Disable the false broadcasts",
																																																																																																				"discovery": "The skyline is a network of secret transmitters",
																																																																																																				"resolution": "The relays can feed the city's emergency network",
																																																																																																				"briefing_lines": [
																																																																																																					{
																																																																																																						"speaker": "Ivo Strand",
																																																																																																						"text": "The antenna lights are cycling out of sequence.",
																																																																																																						"tone": "urgent"
																																																																																																						},
																																																																																																						{
																																																																																																							"speaker": "Ivo Strand",
																																																																																																							"text": "Recover the keys before disabling the patrol.",
																																																																																																							"tone": "practical"
																																																																																																							},
																																																																																																							{
																																																																																																								"speaker": "Ivo Strand",
																																																																																																								"text": "We must return emergency broadcasts to the public.",
																																																																																																								"tone": "hopeful"
																																																																																																								}
																																																																																																								],
																																																																																																								"collectible_clues": [
																																																																																																									{
																																																																																																										"title": "Relay cabinet",
																																																																																																										"text": "Disable the false broadcasts",
																																																																																																										"index": 0
																																																																																																										},
																																																																																																										{
																																																																																																											"title": "Weather meter",
																																																																																																											"text": "The skyline is a network of secret transmitters",
																																																																																																											"index": 1
																																																																																																											},
																																																																																																											{
																																																																																																												"title": "Dish array",
																																																																																																												"text": "The relays can feed the city's emergency network",
																																																																																																												"index": 2
																																																																																																												},
																																																																																																												{
																																																																																																													"title": "Service ladder",
																																																																																																													"text": "Disable the false broadcasts",
																																																																																																													"index": 3
																																																																																																													},
																																																																																																													{
																																																																																																														"ti
