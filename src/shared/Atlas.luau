-- Local coordinates are east, elevation, and distance along the trail, in studs.
-- Array indices are persistent progression IDs. Append new entries when extending a live place.
local Atlas = {}

Atlas.walk = 16
Atlas.sprint = 23
Atlas.jump = 51
Atlas.gravity = 170
Atlas.dayLength = 24 * 60
Atlas.storeName = "BeyondTheClouds_Journal_v1"
Atlas.audio = {
	score = "rbxassetid://1843514537",
	birds = "rbxassetid://9116970949",
	wind = "rbxassetid://9116258071",
	river = "rbxassetid://9120550731",
	falls = "rbxassetid://9120552550",
	bell = "rbxassetid://9113420776",
}
-- Insert badge IDs owned by the published experience. Journal awards work in every place.
Atlas.badgeIds = { firstLight = 0, wanderer = 0, collector = 0, summit = 0 }
Atlas.awards = {
	{ id = "firstLight", name = "First light", detail = "Complete Emerald Forest." },
	{ id = "wanderer", name = "Field naturalist", detail = "Record three hidden views." },
	{ id = "collector", name = "Crystal keeper", detail = "Find ten crystals." },
	{ id = "summit", name = "Beyond the clouds", detail = "Reach the summit bell." },
}
Atlas.trails = {
	{
		name = "Emerald Forest", region = "Fernwood watershed", heading = 0, kind = "forest",
		accent = {164, 198, 137}, weather = {"Clear", "Rain", "Clear", "Mist"},
		stops = {
			{"Fernwood Gate", 0, 0, 0}, {"Otter Ford", -14, 3, 52}, {"Heron's Rest", 6, 7, 109},
			{"Fallen Cedar", -12, 11, 165}, {"Alder Lookout", 5, 17, 221},
		},
		crossings = {"stones", "timber", "log", "moss"},
		gems = {{2, -12, -2}, {3, 13, 4}, {4, -23, 6}},
		view = {stop = 4, side = -31, along = 8, name = "Firefly Hollow"},
	},
	{
		name = "Waterfall Valley", region = "The Seven Veils", heading = -29, kind = "valley",
		accent = {135, 202, 200}, weather = {"Mist", "Clear", "Rain", "Clear"},
		stops = {
			{"Reedwater Landing", 0, 0, 0}, {"Basin Steps", 18, 7, 54}, {"Spray Balcony", -3, 18, 110},
			{"Behind the Veil", 13, 29, 166}, {"Osprey Deck", -4, 42, 225},
		},
		crossings = {"stones", "ledges", "ropes", "moss"},
		gems = {{2, -12, 4}, {3, 13, -4}, {4, 26, 6}},
		view = {stop = 4, side = 33, along = 7, name = "The Listening Cave"},
	},
	{
		name = "Sky Islands", region = "The Aerial Archipelago", heading = -74, kind = "sky",
		accent = {227, 193, 135}, weather = {"Clear", "Mist", "Clear", "Clear"},
		stops = {
			{"Cloudbreak", 0, 0, 0}, {"Kite Mooring", -13, 8, 56}, {"The Drifting Isle", 15, 19, 118},
			{"Windlass", -4, 31, 180}, {"Sunset Anchorage", 15, 43, 240},
		},
		crossings = {"ropes", "ferry", "swing", "skystones"},
		gems = {{1, 11, 6}, {3, -13, 2}, {4, -24, 5}},
		view = {stop = 4, side = -32, along = 8, name = "Cloudwatcher's Perch"},
	},
	{
		name = "Crystal Mountains", region = "Argent Massif", heading = -128, kind = "mountain",
		accent = {173, 197, 225}, weather = {"Snow", "Clear", "Mist", "Snow"},
		stops = {
			{"Snowline Refuge", 0, 0, 0}, {"Blue Moraine", 12, 12, 54}, {"Chimney Shelf", -10, 30, 110},
			{"Quartz Gallery", 8, 47, 166}, {"Argent Pass", -4, 64, 224},
		},
		crossings = {"ice", "climb", "ridge", "wall"},
		gems = {{1, -11, 2}, {3, 11, -2}, {4, -25, 7}},
		view = {stop = 4, side = -33, along = 8, name = "The Blue Lantern"},
	},
	{
		name = "Heaven's Summit", region = "Gardens of the first light", heading = -173, kind = "summit",
		accent = {235, 183, 173}, weather = {"Clear", "Clear", "Mist", "Clear"},
		stops = {
			{"Petal Gate", 0, 0, 0}, {"Orchard in the Air", -13, 8, 55}, {"Bellkeeper's Walk", 11, 18, 112},
			{"Garden of Echoes", -7, 25, 171}, {"The Summit Bell", 4, 31, 230},
		},
		crossings = {"skystones", "swing", "ridge", "timber"},
		gems = {{1, 12, -1}, {3, -12, 4}, {4, 24, 6}},
		view = {stop = 4, side = 32, along = 8, name = "The Dawn Observatory"},
	},
}

function Atlas.key(trail, item)
	return string.format("%d.%d", trail, item)
end

return Atlas
