---@diagnostic disable: undefined-field
local _, LRP = ...

if LRP.isRetail then
	LRP.timelineData = {
		{ -- Raids
			{
				name = "Nerub-ar Palace",
				icon = 5779391,
				encounters = {
					{
						name = "Ulgrax the Devourer",
						icon = 5779390,
						id = 2902,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "The Bloodbound Horror",
						icon = 5779386,
						id = 2917,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Sikran, Captain of the Sureki",
						icon = 5779389,
						id = 2898,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Rasha'nan",
						icon = 5661707,
						id = 2918,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Broodtwister Ovi'nax",
						icon = 5688871,
						id = 2919,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Nexus-Princess Ky'veza",
						icon = 5779388,
						id = 2920,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Silken Court",
						icon = 5779387,
						id = 2921,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Queen Ansurek",
						icon = 5779391,
						id = 2922,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
				},
			},
			{
				name = "Liberation of Undermine",
				icon = 6392630,
				encounters = {
					{
						name = "Vexie and the Geargrinders",
						icon = 6392628,
						id = 3009,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Cauldron of Carnage",
						icon = 6253176,
						id = 3010,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Rik Reverb",
						icon = 6392625,
						id = 3011,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Stix Bunkjunker",
						icon = 6392627,
						id = 3012,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Sprocketmonger Lockenstock",
						icon = 6392626,
						id = 3013,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "One-Armed Bandit",
						icon = 6392624,
						id = 3014,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Mug'Zee, Heads of Security",
						icon = 6392623,
						id = 3015,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Chrome King Gallywix",
						icon = 6392621,
						id = 3016,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
				},
			},
			{
				name = "Manaforge Omega",
				icon = 6997112,
				encounters = {
					{
						name = "Plexus Sentinel",
						icon = 6922080,
						id = 3129,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Loom'ithar",
						icon = 6922087,
						id = 3131,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Soulbinder Naazindhri",
						icon = 6922081,
						id = 3130,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Forgeweaver Araz",
						icon = 6922084,
						id = 3132,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "The Soul Hunters",
						icon = 6922082,
						id = 3122,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Fractillus",
						icon = 6922085,
						id = 3133,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Nexus-King Salhadaar",
						icon = 6922086,
						id = 3134,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
					{
						name = "Dimensius, the All-Devouring",
						icon = 6922083,
						id = 3135,
						[1] = {}, -- Heroic/normal
						[2] = {}, -- Mythic
					},
				},
			}
		},
	}

	-- Dungeons
	if LRP.gs.season == 13 then
		LRP.timelineData[2] = {
		{
			name = "Ara-Kara, City of Echoes",
			icon = 5899326,
			encounters = {
				{
					name = "Avanoxx",
					icon = 237274,
					id = 2926,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Anub'zekt",
					icon = 237274,
					id = 2906,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Ki'katal the Harvester",
					icon = 237274,
					id = 2901,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		},
		{
			name = "City of Threads",
			icon = 5899328,
			encounters = {
				{
					name = "Orator Krix'vizk",
					icon = 237274,
					id = 2907,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Fangs of the Queen",
					icon = 237274,
					id = 2908,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "The Coaglamation",
					icon = 237274,
					id = 2905,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Izo, the Grand Splicer",
					icon = 237274,
					id = 2909,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		},
		{
			name = "The Dawnbreaker",
			icon = 5899330,
			encounters = {
				{
					name = "Speaker Shadowcrown",
					icon = 237274,
					id = 2837,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Anub'ikkaj",
					icon = 237274,
					id = 2838,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Rasha'nan",
					icon = 237274,
					id = 2839,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		},
		{
			name = "The Stonevault",
			icon = 5899333,
			encounters = {
				{
					name = "E.D.N.A.",
					icon = 237274,
					id = 2854,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Skarmorak",
					icon = 237274,
					id = 2880,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Master Machinists",
					icon = 237274,
					id = 2888,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Void Speaker Eirich",
					icon = 237274,
					id = 2883,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		},
		{
			name = "Mists of Tirna Scithe",
			icon = 3601531,
			encounters = {
				{
					name = "Ingra Maloch",
					icon = 237274,
					id = 2397,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Tred'ova",
					icon = 237274,
					id = 2393,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		},
		{
			name = "Necrotic Wake",
			icon = 3601560,
			encounters = {
				{
					name = "Amarth, The Harvester",
					icon = 237274,
					id = 2388,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Surgeon Stitchflesh",
					icon = 237274,
					id = 2389,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Nalthor the Rimebinder",
					icon = 237274,
					id = 2390,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		},
		{
			name = "Siege of Boralus",
			icon = 2011139,
			encounters = {
				{
					name = "Dread Captain Lockwood",
					icon = 237274,
					id = 2109,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Hadal Darkfathom",
					icon = 237274,
					id = 2099,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Viq'Goth",
					icon = 237274,
					id = 2100,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		},
		{
			name = "Grim Batol",
			icon = 409596,
			encounters = {
				{
					name = "General Umbriss",
					icon = 237274,
					id = 1051,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Forgemaster Throngus",
					icon = 237274,
					id = 1050,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Drahga Shadowburner",
					icon = 237274,
					id = 1048,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
				{
					name = "Erudax, the Duke of Below",
					icon = 237274,
					id = 1049,
					[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
					[2] = {}, -- Mythic
				},
			}
		}
	}
	elseif LRP.gs.season == 14 then
		LRP.timelineData[2] = {
			{
				name = "Cinderbrew Meadery",
				icon = 5899327,
				encounters = {
					{
						name = "Brew Master Aldryr",
						icon = 237274,
						id = 2900,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "I'pa",
						icon = 237274,
						id = 2929,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Benk Buzzbee",
						icon = 237274,
						id = 2931,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Goldie Baronbottom",
						icon = 237274,
						id = 2930,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Darkflame Cleft",
				icon = 5899329,
				encounters = {
					{
						name = "Ol' Waxbeard",
						icon = 237274,
						id = 2829,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Blazikon",
						icon = 237274,
						id = 2826,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "The Candle King",
						icon = 237274,
						id = 2787,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "The Darkness",
						icon = 237274,
						id = 2788,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Priory of the Sacred Flame",
				icon = 5899331,
				encounters = {
					{
						name = "Captain Dailcry",
						icon = 237274,
						id = 2847,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Baron Braunpyke",
						icon = 237274,
						id = 2835,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Prioress Murrpray",
						icon = 237274,
						id = 2848,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					}
				}
			},
			{
				name = "The Rookery",
				icon = 5899332,
				encounters = {
					{
						name = "Kyrioss",
						icon = 237274,
						id = 2816,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Stormguard Gorren",
						icon = 237274,
						id = 2861,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Voidstone Monstrosity",
						icon = 237274,
						id = 2836,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					}
				}
			},
			{
				name = "Operation: Floodgate",
				icon = 6392629,
				encounters = {
					{
						name = "Big M.O.M.M.A.",
						icon = 237274,
						id = 3020,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Demolition Duo",
						icon = 237274,
						id = 3019,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Swampface",
						icon = 237274,
						id = 3053,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Geezle Gigazap",
						icon = 237274,
						id = 3054,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Theater of Pain",
				icon = 3601550,
				encounters = {
					{
						name = "An Affront of Challengers",
						icon = 237274,
						id = 2391,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Gorechop",
						icon = 237274,
						id = 2365,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Xav the Unfallen",
						icon = 237274,
						id = 2366,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Kul'tharok",
						icon = 237274,
						id = 2364,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Mordretha",
						icon = 237274,
						id = 2404,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Operation: Mechagon",
				icon = 3024540,
				encounters = {
					{
						name = "Tussle Tonks",
						icon = 237274,
						id = 2257,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "K.U.-J-0.",
						icon = 237274,
						id = 2258,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Machinist's Garden",
						icon = 237274,
						id = 2259,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "King Mechagon",
						icon = 237274,
						id = 2260,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "The MOTHERLODE!!",
				icon = 2011121,
				encounters = {
					{
						name = "Coin-Operated Crowd Pummeler",
						icon = 237274,
						id = 2105,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Azerokk",
						icon = 237274,
						id = 2106,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Rixxa Fluxflame",
						icon = 237274,
						id = 2107,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Mogul Razdunk",
						icon = 237274,
						id = 2108,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
		}
	elseif LRP.gs.season == 15 then
		LRP.timelineData[2] = {
			{
				name = "Ara-Kara, City of Echoes",
				icon = 5899326,
				encounters = {
					{
						name = "Avanoxx",
						icon = 237274,
						id = 2926,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Anub'zekt",
						icon = 237274,
						id = 2906,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Ki'katal the Harvester",
						icon = 237274,
						id = 2901,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "The Dawnbreaker",
				icon = 5899330,
				encounters = {
					{
						name = "Speaker Shadowcrown",
						icon = 237274,
						id = 2837,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Anub'ikkaj",
						icon = 237274,
						id = 2838,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Rasha'nan",
						icon = 237274,
						id = 2839,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Priory of the Sacred Flame",
				icon = 5899331,
				encounters = {
					{
						name = "Captain Dailcry",
						icon = 237274,
						id = 2847,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Baron Braunpyke",
						icon = 237274,
						id = 2835,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Prioress Murrpray",
						icon = 237274,
						id = 2848,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					}
				}
			},
			{
				name = "Operation: Floodgate",
				icon = 6392629,
				encounters = {
					{
						name = "Big M.O.M.M.A.",
						icon = 237274,
						id = 3020,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Demolition Duo",
						icon = 237274,
						id = 3019,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Swampface",
						icon = 237274,
						id = 3053,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Geezle Gigazap",
						icon = 237274,
						id = 3054,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Eco-Dome Al'dani",
				icon = 6921877,
				encounters = {
					{
						name = "Azhiccar",
						icon = 237274,
						id = 3107,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Taah'bat and A'wazj",
						icon = 237274,
						id = 3108,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Soul-Scribe",
						icon = 237274,
						id = 3109,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Halls of Atonement",
				icon = 3601526,
				encounters = {
					{
						name = "Halkias, the Sin-Stained Goliath",
						icon = 237274,
						id = 2401,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Echelon",
						icon = 237274,
						id = 2380,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "High Adjudicator Aleez",
						icon = 237274,
						id = 2403,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Lord Chamberlain",
						icon = 237274,
						id = 2381,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Tazavesh: Streets of Wonder",
				icon = 4058847,
				encounters = {
					{
						name = "Zo'phex the Sentinel",
						icon = 237274,
						id = 2425,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "The Grand Menagerie",
						icon = 237274,
						id = 2441,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Mailroom Mayhem",
						icon = 237274,
						id = 2424,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Myza's Oasis",
						icon = 237274,
						id = 	2440,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "So'azmi",
						icon = 237274,
						id = 2437,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
			{
				name = "Tazavesh: So'leah's Gambit",
				icon = 4062727,
				encounters = {
					{
						name = "Hylbrande",
						icon = 237274,
						id = 2426,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "Timecap'n Hooktail",
						icon = 237274,
						id = 2419,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
					{
						name = "So'leah",
						icon = 237274,
						id = 2442,
						[1] = {phases = {}, events = {}}, -- Heroic/normal (not supported for dungeons)
						[2] = {}, -- Mythic
					},
				}
			},
		}
	end
elseif LRP.isCata then
	LRP.timelineData = {
		{
			{
				name = "Firelands",
				icon = 514278,
				encounters = {
					{
						name = "Beth'tilac",
						icon = 524349,
						id = 1197,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Lord Rhyolith",
						icon = 524350,
						id = 1204,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Alysrazor",
						icon = 512826,
						id = 1206,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Shannox",
						icon = 524351,
						id = 1205,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Baleroc, the Gatekeeper",
						icon = 515033,
						id = 1200,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Majordomo Staghelm",
						icon = 512827,
						id = 1185,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Ragnaros",
						icon = 512617,
						id = 1203,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
				}
			},
			{
				name = "Dragon Soul",
				icon = 535291,
				encounters = {
					{
						name = "Morchok",
						icon = 574789,
						id = 1292,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Warlord Zon'ozz",
						icon = 574794,
						id = 1294,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Yor'sahj the Unsleeping",
						icon = 574793,
						id = 1295,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Hagara the Stormbinder",
						icon = 574787,
						id = 1296,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Ultraxion",
						icon = 574791,
						id = 1297,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Warmaster Blackhorn",
						icon = 574786,
						id = 1298,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
                    {
						name = "Spine of Deathwing",
						icon = 574790,
						id = 1291,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Madness of Deathwing",
						icon = 574788,
						id = 1299,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
				}
			}
		}
	}
elseif LRP.isMists then
	LRP.timelineData = {
		{
			{
				name = "Mogu'shan Vaults",
				icon = 651996,
				encounters = {
					{
						name = "The Stone Guard",
						icon = 625905,
						id = 1395,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Feng the Accursed",
						icon = 625906,
						id = 1390,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Gara'jal the Spiritbinder",
						icon = 625907,
						id = 1434,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					-- {
					-- 	name = "The Spirit Kings",
					-- 	icon = 625908,
					-- 	id = 1436,
					-- 	[1] = {}, -- Normal
					-- 	[2] = {}, -- Heroic
					-- },
					{
						name = "Elegon",
						icon = 625909,
						id = 1500,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Will of the Emperor",
						icon = 625910,
						id = 1407,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
				}
			},
			{
				name = "Heart of Fear",
				icon = 624006,
				encounters = {
					{
						name = "Imperial Vizier Zor'lok",
						icon = 624007,
						id = 1507,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Blade Lord Ta'yak",
						icon = 624008,
						id = 1504,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Garalon",
						icon = 624010,
						id = 1463,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Wind Lord Mel'jarak",
						icon = 624009,
						id = 1498,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Amber-Shaper Un'sok",
						icon = 624011,
						id = 1499,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Grand Empress Shek'zeer",
						icon = 624012,
						id = 1501,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
				}
			},
			{
				name = "Terrace of Endless Spring",
				icon = 627682,
				encounters = {
					{
						name = "Protectors of the Endless",
						icon = 627682,
						id = 1409,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Tsulong",
						icon = 627683,
						id = 1505,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Lei Shi",
						icon = 627684,
						id = 1506,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
					{
						name = "Sha of Fear",
						icon = 627685,
						id = 1431,
						[1] = {}, -- Normal
						[2] = {}, -- Heroic
					},
				}
			}
		}
	}
end

if LRP.gs.debug then
    table.insert(
        LRP.timelineData[1],
        {
            name = "Castle Nathria",
            icon = 3614361,
            encounters = {
                {
                    name = "Shriekwing",
                    icon = 3614368,
                    id = 2398,
                    [1] = {}, -- Heroic/normal
                    [2] = {}, -- Mythic
                },
            }
        }
    )

	table.insert(
        LRP.timelineData[2],
        {
            name = "Theater of Pain",
            icon = 3601550,
            encounters = {
                {
                    name = "An Affront of Challengers",
                    icon = 237274,
                    id = 2391,
                    [1] = {}, -- Heroic/normal
                    [2] = {}, -- Mythic
                },
            }
        }
    )
end

-- Takes in the difficulty data (i.e. the table that holds the phases/events tables) for an encounter/difficulty
-- Adds some fields to prepare it for use by the addon
-- This should be run any time timeline data changes for a fight
function LRP:PrepareDifficultyData(difficultyData)
	for _, phaseInfo in ipairs(difficultyData.phases) do
		for _, eventInfo in ipairs(difficultyData.events) do
			-- Add a time field to the phase entries for encounters
			-- This time field is based on when the specified event happens according to the event table
			-- This is only done to know (estimate) where the phase labels/reminder lines should appear on the timeline
			-- Actual reminders during encounters show based on the events themselves, not based on this estimated time
			if phaseInfo.event == eventInfo.event and phaseInfo.value == eventInfo.value then
				phaseInfo.time = eventInfo.entries[phaseInfo.count][1]
			end
		end
	end

	-- Sort phase changes based on when they occur in the fight
	table.sort(
		difficultyData.phases,
		function(phaseA, phaseB)
			return phaseA.time < phaseB.time
		end
	)

	-- Add a span (fight length) field to timeline data
	-- If one is already present (i.e. manually set), don't decrease it
	-- Also add a type field to data, indicating if it's a raid or dungeon
	if difficultyData.staticSpan then
		difficultyData.span = difficultyData.staticSpan
	else
		local span = math.max(60, difficultyData.staticSpan or 0) -- 60 is the minimum

		for _, spellData in ipairs(difficultyData.events) do
			for _, entry in ipairs(spellData.entries) do
				local startTime = entry[1] -- Number of seconds into the fight that this event occurs
				local duration = entry[2] or 0 -- Number of seconds this event lasts for

				span = math.max(span, math.ceil(startTime + duration))
			end
		end

		difficultyData.span = span
	end
end

function LRP:InitializeTimelineData()
	-- Remove Manaforge Omega on live
	if WOW_PROJECT_ID == 1 and select(4, GetBuildInfo()) < 110200 then
		LRP.timelineData[1][3] = nil
	end

    local mythicIcon = LRP:IconString(LRP.isRetail and "UI-HUD-Minimap-GuildBanner-Mythic-Large" or "DungeonSkull")

    -- Transforms the above table into an infotable that can be interpreted by dropdown widgets
    LRP.timelineDataInfoTable = {
        {
            text = "Raids",
            value = 1,
            children = {}
        }
    }

    if LRP.isRetail then
        table.insert(
            LRP.timelineDataInfoTable,
            {
                text = "Dungeons",
                value = 2,
                children = {}
            }
        )
    end

	-- Construct info table for encounter dropdown
    for instanceType, instances in ipairs(LRP.timelineData) do
        for i, instanceInfo in ipairs(instances) do
            LRP.timelineDataInfoTable[instanceType].children[i] = {
                text = instanceInfo.name,
                icon = instanceInfo.icon,
                value = i,
                children = {}
            }
            
            for j, encounterInfo in ipairs(instanceInfo.encounters) do
                if instanceType == 1 then -- Raid
                    local encounterIcon = LRP:IconString(encounterInfo.icon)
                    
                    if LRP.isRetail then
						-- Color the difficulties with no timelines gray (typically the case during PTR/pre-patch/RWF)
						local heroicHasTimeline = #encounterInfo[1].events > 1
						local mythicHasTimeline = #encounterInfo[2].events > 1

                        LRP.timelineDataInfoTable[instanceType].children[i].children[j] = {
                            text = encounterInfo.name,
                            icon = encounterInfo.icon,
                            value = j,
                            children = {
                                {
                                    text = heroicHasTimeline and "Heroic/Normal" or "|cff7a7a7aHeroic/Normal|r",
                                    value = string.format("%s %s", encounterIcon, encounterInfo.name)
                                },
                                {
                                    text = mythicHasTimeline and "Mythic" or "|cff7a7a7aMythic|r",
                                    icon = "UI-HUD-Minimap-GuildBanner-Mythic-Large",
                                    value = string.format("%s%s %s", mythicIcon, encounterIcon, encounterInfo.name)
                                },
                            }
                        }
                    else
                        LRP.timelineDataInfoTable[instanceType].children[i].children[j] = {
                            text = encounterInfo.name,
                            icon = encounterInfo.icon,
                            value = j,
                            children = {
                                {
                                    text = "Normal",
                                    value = string.format("%s %s", encounterIcon, encounterInfo.name)
                                },
                                {
                                    text = "Heroic",
                                    icon = "DungeonSkull",
                                    value = string.format("%s%s %s", mythicIcon, encounterIcon, encounterInfo.name)
                                },
                            }
                        }
                    end
                else -- Dungeon
					-- Color the difficulties with no timelines gray (typically the case during PTR/pre-patch/RWF)
					local hasTimeline = #encounterInfo[2].events > 1

                    LRP.timelineDataInfoTable[instanceType].children[i].children[j] = {
                        text = hasTimeline and encounterInfo.name or string.format("|cff7a7a7a%s|r", encounterInfo.name),
                        icon = encounterInfo.icon,
                        value = j
                    }
                end
            end
        end
    end

	for _, instances in pairs(LRP.timelineData) do
        for _, instanceInfo in ipairs(instances) do
            for _, encounterInfo in ipairs(instanceInfo.encounters) do
                for _, difficultyInfo in ipairs(encounterInfo) do
					LRP:PrepareDifficultyData(difficultyInfo)
				end
			end
		end
	end

	-- Add the encounter ID and instance type to difficulty info
	-- This is just convenient for use in other places
    for instanceType, instances in pairs(LRP.timelineData) do
        for _, instanceInfo in ipairs(instances) do
            for _, encounterInfo in ipairs(instanceInfo.encounters) do
                for _, difficultyInfo in ipairs(encounterInfo) do
					difficultyInfo.id = encounterInfo.id
					difficultyInfo.instanceType = instanceType == 1 and "RAID" or "DUNGEON"
				end
			end
		end
	end

    -- Populate the "track visibility" table in options
    -- This table determines which tracks show on the timeline
    -- Users can turn certain tracks off in case they are not interested in them (e.g. role-specific abilities like tank slams)
    if not LiquidRemindersSaved.settings.timeline.trackVisibility then LiquidRemindersSaved.settings.timeline.trackVisibility = {} end

    local trackVisibility = LiquidRemindersSaved.settings.timeline.trackVisibility

    -- Raid track visibility
    for instanceType in pairs(LRP.timelineData) do
        for _, instanceInfo in ipairs(LRP.timelineData[instanceType]) do
            for _, encounterInfo in ipairs(instanceInfo.encounters) do
                local encounterID = encounterInfo.id
    
                -- If this is the first time we see this encounter, create a table for it
                if not trackVisibility[encounterID] then
                    trackVisibility[encounterID] = {}
                end
                
                for _, difficultyInfo in ipairs(encounterInfo) do
                    for _, eventInfo in ipairs(difficultyInfo.events) do
                        if eventInfo.show then
                            local spellID = eventInfo.value
        
                            -- If the entry does not exist yet, set it to show by default
                            if trackVisibility[encounterID][spellID] == nil then
                                trackVisibility[encounterID][spellID] = true
                            end
                        end
                    end
                end
            end 
        end
    end

	-- Sync selected profile table to reminder table
	-- This should really only have to be done once, but we might as well do it on login as a safety measure
	-- We ensured that every encounter/difficulty combination has a valid table earlier, so we can make use of that
	local selectedProfiles = LiquidRemindersSaved.settings.timeline.selectedProfiles

	for encounterID, encounterReminders in pairs(LiquidRemindersSaved.reminders) do
		if not selectedProfiles[encounterID] then
			selectedProfiles[encounterID] = {}
		end

		for difficultyID, difficultyReminders in pairs(encounterReminders) do
			-- If no profile (or one that does not exist) is selected, select "default profile" if available, otherwise select a random profile
			local selectedProfileName = selectedProfiles[encounterID][difficultyID]

			if not selectedProfileName or not difficultyReminders[selectedProfileName] then
				if difficultyReminders["Default profile"] then
					selectedProfiles[encounterID][difficultyID] = "Default profile"
				else
					selectedProfiles[encounterID][difficultyID] = next(difficultyReminders)
				end
			end
		end
	end

	-- If somehow we had an encounter selected that no longer exists, select the default one
	-- This might happen when timeline data changes between tiers
	local instanceType = LiquidRemindersSaved.settings.timeline.selectedInstanceType or -1
    local instance = LiquidRemindersSaved.settings.timeline.selectedInstance or -1
    local encounter = LiquidRemindersSaved.settings.timeline.selectedEncounter or -1
    local difficulty = LiquidRemindersSaved.settings.timeline.selectedDifficulty or -1
    local timelineData = LRP.timelineData[instanceType] and LRP.timelineData[instanceType][instance] and LRP.timelineData[instanceType][instance].encounters[encounter] and LRP.timelineData[instanceType][instance].encounters[encounter][difficulty]

	if not timelineData then
		LiquidRemindersSaved.settings.timeline.selectedInstanceType = 1
		LiquidRemindersSaved.settings.timeline.selectedInstance = 1
		LiquidRemindersSaved.settings.timeline.selectedEncounter = 1
		LiquidRemindersSaved.settings.timeline.selectedDifficulty = 2
	end
end