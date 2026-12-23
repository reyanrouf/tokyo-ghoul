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
																																							"checkpoint_title": "Glassmarket relay",
																																							"reward_label": "Glassmarket cleared",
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
																																															]
																																															]
																																															},
																																															{
																																																"title": "The Silent Current",
																																																"zone": "Floodgate Works",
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
																																																			"speaker": "Mina Vale",
																																																			"text": "Each recovered cell gives the control system a stable reading.",
																																																			"tone": "practical"
																																																			},
																																																			{
																																																				"speaker": "Mina Vale",
																																																				"text": "The water needs time to settle after the pumps restart.",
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
																																																							"title": "Intake grate",
																																																							"text": "A locked floodgate could strand the whole neighborhood",
																																																							"index": 1
																																																							},
																																																							{
																																																								"title": "Valve log",
																																																								"text": "The pressure sensors reveal an artificial interference",
																																																								"index": 2
																																																								},
																																																								{
																																																									"title": "Pressure dial",
																																																									"text": "Restore the flood controls",
																																																									"index": 3
																																																									},
																																																									{
																																																										"title": "Overflow sensor",
																																																										"text": "A locked floodgate could strand the whole neighborhood",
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
																																																														"text": "Restore the flood controls"
																																																														},
																																																														{
																																																															"heading": "Evidence",
																																																															"text": "A locked floodgate could strand the whole neighborhood"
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
																																																																								5.0,
																																																																								0.0,
																																																																								-7.0
																																																																								]
																																																																								]
																																																																								},
																																																																								{
																																																																									"title": "Archive of Ash",
																																																																									"zone": "Civic Archive",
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
																																																																												"speaker": "Dr. Sorin Voss",
																																																																												"text": "The drives are the only complete copies.",
																																																																												"tone": "practical"
																																																																												},
																																																																												{
																																																																													"speaker": "Dr. Sorin Voss",
																																																																													"text": "The first guardian knows how to read the resonance.",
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
																																																																																"title": "Sealed transcript",
																																																																																"text": "The oldest records contradict the official story",
																																																																																"index": 1
																																																																																},
																																																																																{
																																																																																	"title": "Security terminal",
																																																																																	"text": "Three researchers signed the original containment plan",
																																																																																	"index": 2
																																																																																	},
																																																																																	{
																																																																																		"title": "Evidence locker",
																																																																																		"text": "Expose the origin of the signal",
																																																																																		"index": 3
																																																																																		},
																																																																																		{
																																																																																			"title": "Reading desk",
																																																																																			"text": "The oldest records contradict the official story",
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
																																																																																						"text": "Surge and combos"
																																																																																						},
																																																																																						{
																																																																																							"heading": "Objective",
																																																																																							"text": "Expose the origin of the signal"
																																																																																							},
																																																																																							{
																																																																																								"heading": "Evidence",
																																																																																								"text": "The oldest records contradict the official story"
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
																																																																																												7.0,
																																																																																												0.0,
																																																																																												4.0
																																																																																												],
																																																																																												[
																																																																																													-7.0,
																																																																																													0.0,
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
																																																																																																		5.0,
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
																																																																																																													"title": "Service ladder",
																																																																																																													"text": "Disable the false broadcasts",
																																																																																																													"index": 3
																																																																																																													},
																																																																																																													{
																																																																																																														"title": "Emergency beacon",
																																																																																																															
																																																																																																														"text": "The skyline is a network of secret transmitters",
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
																																																																																																																	"text": "Surge and combos"
																																																																																																																	},
																																																																																																																	{
																																																																																																																		"heading": "Objective",
																																																																																																																		"text": "Disable the false broadcasts"
																																																																																																																		},
																																																																																																																		{
																																																																																																																			"heading": "Evidence",
																																																																																																																			"text": "The skyline is a network of secret transmitters"
																																																																																																																			}
																																																																																																																			],
																																																																																																																			"time_target": 218.0,
																																																																																																																			"health_target": 68,
																																																																																																																			"reward": 260,
																																																																																																																			"weather": "rain",
																																																																																																																			"checkpoint_title": "Spire Rooftops relay",
																																																																																																																			"reward_label": "Spire Rooftops cleared",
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
																																																																																																																												5.0,
																																																																																																																												0.0,
																																																																																																																												-7.0
																																																																																																																												],
																																																																																																																												[
																																																																																																																													-6.0,
																																																																																																																													0.0,
																																																																																																																													-15.0
																																																																																																																													]
																																																																																																																													]
																																																																																																																													},
																																																																																																																													{
																																																																																																																														"title": "The Hollow Foundry",
																																																																																																																														"zone": "Old Ironworks",
																																																																																																																														"style": "factory",
																																																																																																																														"guide": "Mina Vale",
																																																																																																																														"intro": "The foundry is producing synthetic guardians. Take the regulator cores and stop its prototype before it leaves the facility.",
																																																																																																																														"outro": "The prototype collapses. Its core contains a living echo of the original signal.",
																																																																																																																														"item": "Regulator core",
																																																																																																																														"items": 3,
																																																																																																																														"foes": 4,
																																																																																																																														"boss": true,
																																																																																																																														"color": "#cf7254",
																																																																																																																														"ability": 2,
																																																																																																																														"summary": "Stop the synthetic guardians",
																																																																																																																														"discovery": "A living resonance powers the prototypes",
																																																																																																																														"resolution": "Cooling controls prevent resonance overload",
																																																																																																																														"briefing_lines": [
																																																																																																																															{
																																																																																																																																"speaker": "Mina Vale",
																																																																																																																																"text": "Those machines respond to living energy.",
																																																																																																																																"tone": "urgent"
																																																																																																																																},
																																																																																																																																{
																																																																																																																																	"speaker": "Mina Vale",
																																																																																																																																	"text": "Regulators are designed to prevent a runaway core.",
																																																																																																																																	"tone": "practical"
																																																																																																																																	},
																																																																																																																																	{
																																																																																																																																		"speaker": "Mina Vale",
																																																																																																																																		"text": "The prototype cannot be allowed to cross the service gate.",
																																																																																																																																		"tone": "hopeful"
																																																																																																																																		}
																																																																																																																																		],
																																																																																																																																		"collectible_clues": [
																																																																																																																																			{
																																																																																																																																				"title": "Thermal monitor",
																																																																																																																																				"text": "Stop the synthetic guardians",
																																																																																																																																				"index": 0
																																																																																																																																				},
																																																																																																																																				{
																																																																																																																																					title": "Prototype case",
																																																																																																																																					"text": "A living resonance powers the prototypes",
																																																																																																																																					"index": 1
																																																																																																																																					},
																																																																																																																																					{
																																																																																																																																						"title": "Power bus",
																																																																																																																																						"text": "Cooling controls prevent resonance overload",
																																																																																																																																						"index": 2
																																																																																																																																						},
																																																																																																																																						{
																																																																																																																																							"title": "Conveyor console",
																																																																																																																																							"text": "Stop the synthetic guardians",
																																																																																																																																							"index": 3
																																																																																																																																							},
																																																																																																																																							{
																																																																																																																																								"title": "Cooling valve",
																																																																																																																																								"text": "A living resonance powers the prototypes",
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
																																																																																																																																											"text": "Surge and combos"
																																																																																																																																											},
																																																																																																																																											{
																																																																																																																																												"heading": "Objective",
																																																																																																																																												"text": "Stop the synthetic guardians"
																																																																																																																																												},
																																																																																																																																												{
																																																																																																																																													"heading": "Evidence",
																																																																																																																																													"text": "A living resonance powers the prototypes"
																																																																																																																																													}
																																																																																																																																													],
																																																																																																																																													"time_target": 240.0,
																																																																																																																																													"health_target": 65,
																																																																																																																																													"reward": 300,
																																																																																																																																													"weather": "embers",
																																																																																																																																													"checkpoint_title": "Old Ironworks relay",
																																																																																																																																													"reward_label": "Old Ironworks cleared",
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
																																																																																																																																																						5.0,
																																																																																																																																																						0.0,
																																																																																																																																																						-7.0
																																																																																																																																																						],
																																																																																																																																																						[
																																																																																																																																																							-6.0,
																																																																																																																																																							0.0,
																																																																																																																																																							-15.0
																																																																																																																																																							]
																																																																																																																																																						]
																																																																																																																																																					},
																																																																																																																																																					{
																																																																																																																																																						"title": "Broken Compass",
																																																																																																																																																						"zone": "Transit Labyrinth",
																																																																																																																																																						"style": "tunnel",
																																																																																																																																																						"guide": "Dr. Sorin Voss",
																																																																																																																																																						"intro": "The signal is distorting your senses. Follow the recovery beacons and clear the passage before your strength fades.",
																																																																																																																																																						"outro": "You learn to separate your own thoughts from the echo. A controlled surge becomes possible.",
																																																																																																																																																						"item": "Recovery beacon",
																																																																																																																																																						"items": 4,
																																																																																																																																																						"foes": 4,
																																																																																																																																																						"boss": false,
																																																																																																																																																						"color": "#8274b9",
																																																																																																																																																						"ability": 3,
																																																																																																																																																						"summary": "Find a safe route through distortion",
																																																																																																																																																						"discovery": "The echo can imitate familiar voices",
																																																																																																																																																						"resolution": "The beacons project a reliable route",
																																																																																																																																																						"briefing_lines": [
																																																																																																																																																								{
																																																																																																																																																									"speaker": "Dr. Sorin Voss",
																																																																																																																																																									"text": "Ignore any voice that asks you to abandon the beacons.",
																																																																																																																																																									"tone": "urgent"
																																																																																																																																																									},
																																																																																																																																																									{
																																																																																																																																																										"speaker": "Dr. Sorin Voss",
																																																																																																																																																										"text": "The recovery network will bring you back to a stable reading.",
																																																																																																																																																										"tone": "practical"
																																																																																																																																																										},
																																																																																																																																																										{
																																																																																																																																																											"speaker": "Dr. Sorin Voss",
																																																																																																																																																											"text": "The recovery network will bring you back to a stable reading.",
																																																																																																																																																											"tone": "practical"
																																																																																																																																																											},
																																																																																																																																																											{
																																																																																																																																																												"speaker": "Dr. Sorin Voss",
																																																																																																																																																												"text": "Control the echo rather than fighting your own thoughts.",
																																																																																																																																																												"tone": "hopeful"
																																																																																																																																																												}
																																																																																																																																																												],
																																																																																																																																																												"collectible_clues": [
																																																																																																																																																													{
																																																																																																																																																														"title": "Wayfinding light",
																																																																																																																																																														"text": "Find a safe route through distortion",
																																																																																																																																																														"index": 0
																																																																																																																																																														},
																																																																																																																																																														{
																																																																																																																																																															"title": "Transit map",
																																																																																																																																																															"text": "The echo can imitate familiar voices",
																																																																																																																																																															"index": 1
																																																																																																																																																															},
																																																																																																																																																															{
																																																																																																																																																																"title": "Recovery post",
																																																																																																																																																																"text": "The beacons project a reliable route",
																																																																																																																																																																"index": 2
																																																																																																																																																																},
																																																																																																																																																																{
																																																																																																																																																																	"title": "Maintenance locker",
																																																																																																																																																																	"text": "Find a safe route through distortion",
																																																																																																																																																																	"index": 3
																																																																																																																																																																	},
																																																																																																																																																																	{
																																																																																																																																																																		"title": "Signal junction",
																																																																																																																																																																		"text": "The echo can imitate familiar voices",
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
																																																																																																																																																																					"text": "Improved surge"
																																																																																																																																																																					},
																																																																																																																																																																					{
																																																																																																																																																																						"heading": "Objective",
																																																																																																																																																																						"text": "Find a safe route through distortion"
																																																																																																																																																																						},
																																																																																																																																																																						{
																																																																																																																																																																							"heading": "Evidence",
																																																																																																																																																																							"text": "The echo can imitate familiar voices"
																																																																																																																																																																							}
																																																																																																																																																																							],
																																																																																																																																																																							"time_target": 262.0,
																																																																																																																																																																							"health_target": 62,
																																																																																																																																																																							"reward": 340,
																																																																																																																																																																							"weather": "mist",
																																																																																																																																																																							"checkpoint_title": "Transit Labyrinth relay",
																																																																																																																																																																							"reward_label": "Transit Labyrinth cleared",
																																																																																																																																																																							"danger": 3,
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
																																																																																																																																																																																	5.0,
																																																																																																																																																																																	0.0,
																																																																																																																																																																																	-7.0
																																																																																																																																																																																	],
																																																																																																																																																																																	[
																																																																																																																																																																																		-6.0,
																																																																																																																																																																																		0.0,
																																																																																																																																																																																		-15.0
																																																																																																																																																																																		]
																																																																																																																																																																																		]
																																																																																																																																																																																		},
																																																																																																																																																																																		{
																																																																																																																																																																																			"title": "The Other Side",
																																																																																																																																																																																			"zone": "Saltwater Pier",
																																																																																																																																																																																			"style": "dock",
																																																																																																																																																																																			"guide": "Ivo Strand",
																																																																																																																																																																																			"intro": "A rescue vessel needs supplies. Recover the emergency flares, defend the cargo route, and leave through the lighthouse gate.",
																																																																																																																																																																																			"outro": "The civilians escape. You decide to remain behind until the real source is shut down.",
																																																																																																																																																																																			"item": "Emergency flare",
																																																																																																																																																																																			"items": 3,
																																																																																																																																																																																			"foes": 5,
																																																																																																																																																																																			"boss": false,
																																																																																																																																																																																			"color": "#58a5bb",
																																																																																																																																																																																			"ability": 3,
																																																																																																																																																																																			"summary": "Make the rescue route safe",
																																																																																																																																																																																			"discovery": "Civilians are waiting beyond the harbor",
																																																																																																																																																																																			"resolution": "The flares signal a vessel outside the breakwater",
																																																																																																																																																																																			"briefing_lines": [
																																																																																																																																																																																				{
																																																																																																																																																																																					"speaker": "Ivo Strand",
																																																																																																																																																																																					"text": "The rescue crew can see the lighthouse from offshore.",
																																																																																																																																																																																					"tone": "urgent"
																																																																																																																																																																																					},
																																																																																																																																																																																					{
																																																																																																																																																																																						"speaker": "Ivo Strand",
																																																																																																																																																																																						"text": "Each flare marks a clearance lane.",
																																																																																																																																																																																						"tone": "practical"
																																																																																																																																																																																						},
																																																																																																																																																																																						{
																																																																																																																																																																																							"speaker": "Ivo Strand",
																																																																																																																																																																																							"text": "The cargo route must be clear before the rescue can proceed.",
																																																																																																																																																																																							"tone": "hopeful"
																																																																																																																																																																																							}
																																																																																																																																																																																							],
																																																																																																																																																																																							"collectible_clues": [
																																																																																																																																																																																								{
																																																																																																																																																																																									"title": "Rescue strobe",
																																																																																																																																																																																									"text": "Make the rescue route safe",
																																																																																																																																																																																									"index": 0
																																																																																																																																																																																									},
																																																																																																																																																																																									{
																																																																																																																																																																																										"title": "Shipping manifest",
																																																																																																																																																																																										"text": "Civilians are waiting beyond the harbor",
																																																																																																																																																																																										"index": 1
																																																																																																																																																																																										},
																																																																																																																																																																																										{
																																																																																																																																																																																											"title": "Dock cleat",
																																																																																																																																																																																											"text": "The flares signal a vessel outside the breakwater",
																																																																																																																																																																																											"index": 2
																																																																																																																																																																																											},
																																																																																																																																																																																											{
																																																																																																																																																																																												"title": "Lighthouse switch",
																																																																																																																																																																																												"text": "Make the rescue route safe",
																																																																																																																																																																																												"index": 3
																																																																																																																																																																																												},
																																																																																																																																																																																												{
																																																																																																																																																																																													"title": "Cargo seal",
																																																																																																																																																																																													"text": "Civilians are waiting beyond the harbor",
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
																																																																																																																																																																																																"text": "Improved surge"
																																																																																																																																																																																																},
																																																																																																																																																																																																{
																																																																																																																																																																																																	"heading": "Objective",
																																																																																																																																																																																																	"text": "Make the rescue route safe"
																																																																																																																																																																																																	},
																																																																																																																																																																																																	{
																																																																																																																																																																																																		"heading": "Evidence",
																																																																																																																																																																																																		"text": "Civilians are waiting beyond the harbor"
																																																																																																																																																																																																		}
																																																																																																																																																																																																		],
																																																																																																																																																																																																		"time_target": 284.0,
																																																																																																																																																																																																		"health_target": 59,
																																																																																																																																																																																																		"reward": 380,
																																																																																																																																																																																																		"weather": "rain",
																																																																																																																																																																																																		"checkpoint_title": "Saltwater Pier relay",
																																																																																																																																																																																																		"reward_label": "Saltwater Pier cleared",
																																																																																																																																																																																																		"danger": 3,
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
																																																																																																																																																																																																											5.0,
																																																																																																																																																																																																											0.0,
																																																																																																																																																																																																											-7.0
																																																																																																																																																																																																											],
																																																																																																																																																																																																											[
																																																																																																																																																																																																												-6.0,
																																																																																																																																																																																																												0.0,
																																																																																																																																																																																																												-15.0
																																																																																																																																																																																																												],
																																																																																																																																																																																																												[
																																																																																																																																																																																																													7.0,
																																																																																																																																																																																																													0.0,
																																																																																																																																																																																																													-22.0
																																																																																																																																																																																																													]
																																																																																																																																																																																																													]
																																																																																																																																																																																																													},
																																																																																																																																																																																																													{
																																																																																																																																																																																																														"title": "A Fault in the Sky",
																																																																																																																																																																																																														"zone": "Weather Observatory",
																																																																																																																																																																																																														"style": "lab",
																																																																																																																																																																																																														"guide": "Celeste Ray",
																																																																																																																																																																																																														"intro": "Celeste can locate the source, but the telescope network needs calibration. Retrieve the lenses and defeat the directorate's warden.",
																																																																																																																																																																																																														"outro": "The telescope points to the mountain beyond the city. The signal is coming from beneath it.",
																																																																																																																																																																																																														"item": "Calibration lens",
																																																																																																																																																																																																														"items": 4,
																																																																																																																																																																																																														"foes": 5,
																																																																																																																																																																																																														"boss": true,
																																																																																																																																																																																																														"color": "#97d4df",
																																																																																																																																																																																																														"ability": 3,
																																																																																																																																																																																																														"summary": "Locate the source of the echo",
																																																																																																																																																																																																														"discovery": "A mountain installation appears in the receiver data",
																																																																																																																																																																																																														"resolution": "The lenses filter interference from the lower atmosphere",
																																																																																																																																																																																																														"briefing_lines": [
																																																																																																																																																																																																															{
																																																																																																																																																																																																																"speaker": "Celeste Ray",
																																																																																																																																																																																																																"text": "Calibration lenses separate a true signal from reflections.",
																																																																																																																																																																																																																"tone": "urgent"
																																																																																																																																																																																																																},
																																																																																																																																																																																																																{
																																																																																																																																																																																																																	"speaker": "Celeste Ray",
																																																																																																																																																																																																																	"text": "My instruments point beyond the city.",
																																																																																																																																																																																																																	"tone": "practical"
																																																																																																																																																																																																																	},
																																																																																																																																																																																																																	{
																																																																																																																																																																																																																		"speaker": "Celeste Ray",
																																																																																																																																																																																																																		"text": "A warden is guarding the last working receiver.",
																																																																																																																																																																																																																		"tone": "hopeful"
																																																																																																																																																																																																																		}
																																																																																																																																																																																																																		],
																																																																																																																																																																																																																		"collectible_clues": [
																																																																																																																																																																																																																			{
																																																																																																																																																																																																																				"title": "Calibration bench",
																																																																																																																																																																																																																				"text": "Locate the source of the echo",
																																																																																																																																																																																																																				"index": 0
																																																																																																																																																																																																																				},
																																																																																																																																																																																																																				{
																																																																																																																																																																																																																					"title": "Optics tray",
																																																																																																																																																																																																																					"text": "A mountain installation appears in the receiver data",
																																																																																																																																																																																																																					"index": 1
																																																																																																																																																																																																																					},
																																																																																																																																																																																																																					{
																																																																																																																																																																																																																						"title": "Sky monitor",
																																																																																																																																																																																																																						"text": "The lenses filter interference from the lower atmosphere",
																																																																																																																																																																																																																						"index": 2
																																																																																																																																																																																																																						},
																																																																																																																																																																																																																						{
																																																																																																																																																																																																																							"title": "Dome controls",
																																																																																																																																																																																																																							"text": "Locate the source of the echo",
																																																																																																																																																																																																																							"index": 3
																																																																																																																																																																																																																							},
																																																																																																																																																																																																																							{
																																																																																																																																																																																																																								"title": "Weather register",
																																																																																																																																																																																																																								"text": "A mountain installation appears in the receiver data",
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
																																																																																																																																																																																																																											"text': "Improved surge"
																																																																																																																																																																																																																											},
																																																																																																																																																																																																																											{
																																																																																																																																																																																																																												"heading": "Objective",
																																																																																																																																																																																																																												"text": "Locate the source of the echo"
																																																																																																																																																																																																																												},
																																																																																																																																																																																																																												{
																																																																																																																																																																																																																													"heading": "Evidence",
																																																																																																																																																																																																																													"text": "A mountain installation appears in the receiver data"
																																																																																																																																																																																																																													}
																																																																																																																																																																																																																													],
																																																																																																																																																																																																																													"time_target": 306.0,
																																																																																																																																																																																																																													"health_target": 56,
																																																																																																																																																																																																																													"reward": 420,
																																																																																																																																																																																																																													"weather": "mist",
																																																																																																																																																																																																																													"checkpoint_title": "Weather Observatory relay",
																																																																																																																																																																																																																													"reward_label": "Weather Observatory cleared",
																																																																																																																																																																																																																													"danger": 3,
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
																																																																																																																																																																																																																																							5.0,
																																																																																																																																																																																																																																							0.0,
																																																																																																																																																																																																																																							-7.0
																																																																																																																																																																																																																																							],
																																																																																																																																																																																																																																							[
																																																																																																																																																																																																																																								-6.0,
																																																																																																																																																																																																																																								0.0,
																																																																																																																																																																																																																																								-15.0
																																																																																																																																																																																																																																								],
																																																																																																																																																																																																																																								[
																																																																																																																																																																																																																																									7.0,
																																																																																																																																																																																																																																									0.0,
																																																																																																																																																																																																																																									-22.0
																																																																																																																																																																																																																																									]
																																																																																																																																																																																																																																									]
																																																																																																																																																																																																																																									},
																																																																																																																																																																																																																																									{
																																																																																																																																																																																																																																										"title": "Nocturne Protocol",
																																																																																																																																																																																																																																										"zone": "Directorate Tower",
																																																																																																																																																																																																																																										"style": "tower",
																																																																																																																																																																																																																																										"guide": "Celeste Ray",
																																																																																																																																																																																																																																										"intro": "The tower controls the city's emergency grid. Break its security network and disable the command guardian.",
																																																																																																																																																																																																																																										"outro": "The grid is liberated. The last transmitter is broadcasting from a buried observatory.",
																																																																																																																																																																																																																																										"item": "Access token",
																																																																																																																																																																																																																																										"items": 4,
																																																																																																																																																																																																																																										"foes": 5,
																																																																																																																																																																																																																																										"boss": true,
																																																																																																																																																																																																																																										"color": "#bb659d",
																																																																																																																																																																																																																																										"ability": 4,
																																																																																																																																																																																																																																										"summary": "Reclaim the city grid",
																																																																																																																																																																																																																																										"discovery": "The Directorate built a concealed emergency network",
																																																																																																																																																																																																																																										"resolution": "The tower broadcasts to an underground relay",
																																																																																																																																																																																																																																										"briefing_lines": [
																																																																																																																																																																																																																																											{
																																																																																																																																																																																																																																												"speaker": "Celeste Ray",
																																																																																																																																																																																																																																												"text": "The emergency grid is being held behind access locks.",
																																																																																																																																																																																																																																												"tone": "urgent"
																																																																																																																																																																																																																																												},
																																																																																																																																																																																																																																												{
																																																																																																																																																																																																																																													"speaker": "Celeste Ray",
																																																																																																																																																																																																																																													"text": "The access tokens can restore the local controls.",
																																																																																																																																																																																																																																													"tone": "practical"
																																																																																																																																																																																																																																													},
																																																																																																																																																																																																																																													{
																																																																																																																																																																																																																																														"speaker": "Celeste Ray",
																																																																																																																																																																																																																																														"text": "Do not let the command guardian reach the relay.",
																																																																																																																																																																																																																																														"tone": "hopeful"
																																																																																																																																																																																																																																														}
																																																																																																																																																																																																																																														],
																																																																																																																																																																																																																																														"collectible_clues": [
																																																																																																																																																																																																																																															{
																																																																																																																																																																																																																																																"title": "Access panel",
																																																																																																																																																																																																																																																"text": "Reclaim the city grid",
																																																																																																																																																																																																																																																"index": 0
																																																																																																																																																																																																																																																},
																																																																																																																																																																																																																																																{
																																																																																																																																																																																																																																																	"title": "Command log",
																																																																																																																																																																																																																																																	"text": "The Directorate built a concealed emergency network",
																																																																																																																																																																																																																																																	"index": 1
																																																																																																																																																																																																																																																	},
																																																																																																																																																																																																																																																	{
																																																																																																																																																																																																																																																		"title": "Power trunk",
																																																																																																																																																																																																																																																		"text": "The tower broadcasts to an underground relay",
																																																																																																																																																																																																																																																		"index": 2
																																																																																																																																																																																																																																																		},
																																																																																																																																																																																																																																																		{
																																																																																																																																																																																																																																																			"title": "Signal router",
																																																																																																																																																																																																																																																			"text": "Reclaim the city grid",
																																																																																																																																																																																																																																																			"index": 3
																																																																																																																																																																																																																																																			},
																																																																																																																																																																																																																																																			{
																																																																																																																																																																																																																																																				"title": "Emergency console",
																																																																																																																																																																																																																																																				"text": "The Directorate built a concealed emergency network",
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
																																																																																																																																																																																																																																																							"text": "Mastered surge"
																																																																																																																																																																																																																																																							},
																																																																																																																																																																																																																																																							{
																																																																																																																																																																																																																																																								"heading": "Objective",
																																																																																																																																																																																																																																																								"text": "Reclaim the city grid"
																																																																																																																																																																																																																																																								},
																																																																																																																																																																																																																																																								{
																																																																																																																																																																																																																																																									"heading": "Evidence",
																																																																																																																																																																																																																																																									"text": "The Directorate built a concealed emergency network"
																																																																																																																																																																																																																																																									}
																																																																																																																																																																																																																																																									],
																																																																																																																																																																																																																																																									"time_target": 328.0,
																																																																																																																																																																																																																																																									"health_target": 53,
																																																																																																																																																																																																																																																									"reward": 460,
																																																																																																																																																																																																																																																									"weather": "haze",
																																																																																																																																																																																																																																																									"checkpoint_title": "Directorate Tower relay",
																																																																																																																																																																																																																																																									"reward_label": "Directorate Tower cleared",
																																																																																																																																																																																																																																																									"danger": 4,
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
																																																																																																																																																																																																																																																																			5.0,
																																																																																																																																																																																																																																																																			0.0,
																																																																																																																																																																																																																																																																			-7.0
																																																																																																																																																																																																																																																																			],
																																																																																																																																																																																																																																																																			[
																																																																																																																																																																																																																																																																				-6.0,
																																																																																																																																																																																																																																																																				0.0,
																																																																																																																																																																																																																																																																				-15.0
																																																																																																																																																																																																																																																																				],
																																																																																																																																																																																																																																																																				[
																																																																																																																																																																																																																																																																					7.0,
																																																																																																																																																																																																																																																																					0.0,
																																																																																																																																																																																																																																																																					-22.0
																																																																																																																																																																																																																																																																					]
																																																																																																																																																																																																																																																																					]
																																																																																																																																																																																																																																																																					},
																																																																																																																																																																																																																																																																					{
																																																																																																																																																																																																																																																																						"title": "Into the Quiet",
																																																																																																																																																																																																																																																																						"zone": "Mountain Vault",
																																																																																																																																																																																																																																																																						"style": "vault",
																																																																																																																																																																																																																																																																						"guide": "Dr. Sorin Voss",
																																																																																																																																																																																																																																																																						"intro": "The vault must be stabilized before the last transmitter can be reached. Collect its seals and withstand the final guard.",
																																																																																																																																																																																																																																																																						"outro": "The vault opens. You realize the signal can be contained without destroying the people connected to it.",
																																																																																																																																																																																																																																																																						"item": "Containment seal",
																																																																																																																																																																																																																																																																						"items": 4,
																																																																																																																																																																																																																																																																						"foes": 6,
																																																																																																																																																																																																																																																																						"boss": true,
																																																																																																																																																																																																																																																																						"color": "#7a9f83",
																																																																																																																																																																																																																																																																						"ability": 4,
																																																																																																																																																																																																																																																																						"summary": "Stabilize the containment vault",
																																																																																																																																																																																																																																																																						"discovery": "The echo can be isolated without destroying its carriers",
																																																																																																																																																																																																																																																																						"resolution": "Every seal closes a different resonance channel",
																																																																																																																																																																																																																																																																						"briefing_lines": [
																																																																																																																																																																																																																																																																							{
																																																																																																																																																																																																																																																																								"speaker": "Dr. Sorin Voss",
																																																																																																																																																																																																																																																																								"text": "The vault seals hold the resonance inside separate channels.",
																																																																																																																																																																																																																																																																								"tone": "urgent"
																																																																																																																																																																																																																																																																								},
																																																																																																																																																																																																																																																																								{
																																																																																																																																																																																																																																																																									"speaker": "Dr. Sorin Voss",
																																																																																																																																																																																																																																																																									"text": "Recover all seals before reaching the gate.",
																																																																																																																																																																																																																																																																									"tone": "practical"
																																																																																																																																																																																																																																																																									},
																																																																																																																																																																																																																																																																									{
																																																																																																																																																																																																																																																																										"speaker": "Dr. Sorin Voss",
																																																																																																																																																																																																																																																																										"text": "Containment is still possible.",
																																																																																																																																																																																																																																																																										"tone": "hopeful"
																																																																																																																																																																																																																																																																										}
																																																																																																																																																																																																																																																																										],
																																																																																																																																																																																																																																																																										"collectible_clues": [
																																																																																																																																																																																																																																																																											{
																																																																																																																																																																																																																																																																												"title": "Seal pedestal",
																																																																																																																																																																																																																																																																												"text": "Stabilize the containment vault",
																																																																																																																																																																																																																																																																												"index": 0
																																																																																																																																																																																																																																																																												},
																																																																																																																																																																																																																																																																												{
																																																																																																																																																																																																																																																																													"title": "Cooling sensor",
																																																																																																																																																																																																																																																																													"text": "The echo can be isolated without destroying its carriers",
																																																																																																																																																																																																																																																																													"index": 1
																																																																																																																																																																																																																																																																													},
																																																																																																																																																																																																																																																																													{
																																																																																																																																																																																																																																																																														"title": "Containment log",
																																																																																																																																																																																																																																																																														"text": "Every seal closes a different resonance channel",
																																																																																																																																																																																																																																																																														"index": 2
																																																																																																																																																																																																																																																																														},
																																																																																																																																																																																																																																																																														{
																																																																																																																																																																																																																																																																															"title": "Vault lock",
																																																																																																																																																																																																																																																																															"text": "Stabilize the containment vault",
																																																																																																																																																																																																																																																																															"index": 3
																																																																																																																																																																																																																																																																															},
																																																																																																																																																																																																																																																																															{
																																																																																																																																																																																																																																																																																"title": "Pressure vent",
																																																																																																																																																																																																																																																																																"text": "The echo can be isolated without destroying its carriers",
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
																																																																																																																																																																																																																																																																																			"text": "Mastered surge"
																																																																																																																																																																																																																																																																																			},
																																																																																																																																																																																																																																																																																			{
																																																																																																																																																																																																																																																																																				"heading": "Objective",
																																																																																																																																																																																																																																																																																				"text": "Stabilize the containment vault"
																																																																																																																																																																																																																																																																																				},
																																																																																																																																																																																																																																																																																				{
																																																																																																																																																																																																																																																																																					"heading": "Evidence",
																																																																																																																																																																																																																																																																																					"text": "The echo can be isolated without destroying its carriers"
																																																																																																																																																																																																																																																																																					}
																																																																																																																																																																																																																																																																																					],
																																																																																																																																																																																																																																																																																					"time_target": 350.0,
																																																																																																																																																																																																																																																																																					"health_target": 50,
																																																																																																																																																																																																																																																																																					"reward": 500,
																																																																																																																																																																																																																																																																																					"weather": "dust",
																																																																																																																																																																																																																																																																																					"checkpoint_title": "Mountain Vault relay",
																																																																																																																																																																																																																																																																																					"reward_label": "Mountain Vault cleared",
																																																																																																																																																																																																																																																																																					"danger": 4,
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
																																																																																																																																																																																																																																																																																																5.0,
																																																																																																																																																																																																																																																																																																0.0,
																																																																																																																																																																																																																																																																																																-7.0
																																																																																																																																																																																																																																																																																																],
																																																																																																																																																																																																																																																																																																[
																																																																																																																																																																																																																																																																																																	-6.0,
																																																																																																																																																																																																																																																																																																	0.0,
																																																																																																																																																																																																																																																																																																	-15.0
																																																																																																																																																																																																																																																																																																	],
																																																																																																																																																																																																																																																																																																	[
																																																																																																																																																																																																																																																																																																		7.0,
																																																																																																																																																																																																																																																																																																		0.0,
																																																																																																																																																																																																																																																																																																		-22.0
																																																																																																																																																																																																																																																																																																	],
																																																																																																																																																																																																																																																																																																	[
																																																																																																																																																																																																																																																																																																		-5.0,
																																																																																																																																																																																																																																																																																																		0.0,
																																																																																																																																																																																																																																																																																																		-24.0
																																																																																																																																																																																																																																																																																																	]
																																																																																																																																																																																																																																																																																																]
																																																																																																																																																																																																																																																																																															},
																																																																																																																																																																																																																																																																																															{
																																																																																																																																																																																																																																																																																																"title": "Dawn Without Echo",
																																																																																																																																																																																																																																																																																																		"zone": "The Resonance Chamber",
																																																																																																																																																																																																																																																																																																				"style": "chamber",
																																																																																																																																																																																																																																																																																																						"guide": "Mina Vale",
																																																																																																																																																																																																																																																																																																								"intro": "Bring the resonance anchors online, confront the final guardian, and silence the transmitter. This time you choose what the power means.",
																																																																																																																																																																																																																																																																																																										"outro": "The city wakes to a normal sunrise. Ren keeps a trace of the echo, but it no longer controls him.",
																																																																																																																																																																																																																																																																																																												"item": "Resonance anchor",
																																																																																																																																																																																																																																																																																																														"items": 5,
																																																																																																																																																																																																																																																																																																																"foes": 6,
																																																																																																																																																																																																																																																																																																																		"boss": true,
																																																																																																																																																																																																																																																																																																																				"color": "#e9b782",
																																																																																																																																																																																																																																																																																																																						"ability": 4,
																																																																																																																																																																																																																																																																																																																								"summary": "Contain the resonance permanently",
																																																																																																																																																																																																																																																																																																																										"discovery": "Ren can separate the echo from the city",
																																																																																																																																																																																																																																																																																																																												"resolution": "The final anchor closes the last active channel",
																																																																																																																																																																																																																																																																																																																														"briefing_lines": [
																																																																																																																																																																																																																																																																																																																																		{
																																																																																																																																																																																																																																																																																																																																							"speaker": "Mina Vale",
																																																																																																																																																																																																																																																																																																																																											"text": "The anchors can close the transmitter without destroying the tower.",
																																																																																																																																																																																																																																																																																																																																															"tone": "urgent"
																																																																																																																																																																																																																																																																																																																																																		},
																																																																																																																																																																																																																																																																																																																																																					{
																																																																																																																																																																																																																																																																																																																																																										"speaker": "Mina Vale",
																																																																																																																																																																																																																																																																																																																																																														"text": "Keep your own thoughts separate from the network.",
																																																																																																																																																																																																																																																																																																																																																																		"tone": "practical"
																																																																																																																																																																																																																																																																																																																																																																					},
																																																																																																																																																																																																																																																																																																																																																																								{
																																																																																																																																																																																																																																																																																																																																																																													"speaker": "Mina Vale",
																																																																																																																																																																																																																																																																																																																																																																																	"text": "Once the guardian falls, use the final relay.",
																																																																																																																																																																																																																																																																																																																																																																																					"tone": "hopeful"
																																																																																																																																																																																																																																																																																																																																																																																								}
																																																																																																																																																																																																																																																																																																																																																																																										],
																																																																																																																																																																																																																																																																																																																																																																																												"collectible_clues": [
																																																																																																																																																																																																																																																																																																																																																																																																{
																																																																																																																																																																																																																																																																																																																																																																																																					"title": "Resonance pedestal",
																																																																																																																																																																																																																																																																																																																																																																																																									"text": "Contain the resonance permanently",
																																																																																																																																																																																																																																																																																																																																																																																																													"index": 0
																																																																																																																																																																																																																																																																																																																																																																																																																},
																																																																																																																																																																																																																																																																																																																																																																																																																			{
																																																																																																																																																																																																																																																																																																																																																																																																																								"title": "Signal prism",
																																																																																																																																																																																																																																																																																																																																																																																																																												"text": "Ren can separate the echo from the city",
																																																																																																																																																																																																																																																																																																																																																																																																																																"index": 1
																																																																																																																																																																																																																																																																																																																																																																																																																																			},
																																																																																																																																																																																																																																																																																																																																																																																																																																						{
																																																																																																																																																																																																																																																																																																																																																																																																																																											"title": "Containment frame",
																																																																																																																																																																																																																																																																																																																																																																																																																																															"text": "The final anchor closes the last active channel",
																																																																																																																																																																																																																																																																																																																																																																																																																																																			"index": 2
																																																																																																																																																																																																																																																																																																																																																																																																																																																						},
																																																																																																																																																																																																																																																																																																																																																																																																																																																									{
																																																																																																																																																																																																																																																																																																																																																																																																																																																														"title": "Core monitor",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																		"text": "Contain the resonance permanently",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																						"index": 3
																																																																																																																																																																																																																																																																																																																																																																																																																																																																									},
																																																																																																																																																																																																																																																																																																																																																																																																																																																																												{
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																	"title": "Final transmitter",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																					"text": "Ren can separate the echo from the city",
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
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																												"text": "Mastered surge"
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																															},
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																		{
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																							"heading": "Objective",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																											"text": "Contain the resonance permanently"
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																														},
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																	{
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																						"heading": "Evidence",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																										"text": "Ren can separate the echo from the city"
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																													}
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																															],
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																	"time_target": 372.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																			"health_target": 47,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																					"reward": 540,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																							"weather": "clear",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																									"checkpoint_title": "The Resonance Chamber relay",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																											"reward_label": "The Resonance Chamber cleared",
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																													"danger": 4,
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
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																							],
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																										[
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																															7.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																			0.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																							-14.0
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																										],
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																													[
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																		-8.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																						0.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																										-22.0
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
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																5.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																				0.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																								-7.0
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																											],
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																														[
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																			-6.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																							0.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																											-15.0
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																														],
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																	[
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																						7.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																										0.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																														-22.0
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																	],
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																				[
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																									-5.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																													0.0,
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																	-24.0
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																				]
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																						]
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																							}
																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																							]
