-- Geometry shared by the route, vegetation and architecture.
local S = {}
local up = Vector3.yAxis
S.wood = Color3.fromRGB(109, 80, 53)
S.bark = Color3.fromRGB(78, 66, 49)
S.rope = Color3.fromRGB(134, 113, 82)
S.rock = Color3.fromRGB(91, 103, 103)
S.moss = Color3.fromRGB(109, 131, 79)
S.gold = Color3.fromRGB(222, 188, 117)
function S.model(parent, name)
	local model = Instance.new("Model")
	model.Name, model.Parent = name, parent
	return model
end
function S.part(parent, name, size, frame, color, material, solid, shape)
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame = name, size, frame
	part.Color, part.Material = color, material
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, solid == true, solid == true, false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then part.Shape = shape end
	part.Parent = parent
	return part
end
function S.ball(parent, name, p, size, color, material, solid, tilt)
	return S.part(parent, name, size, CFrame.new(p) * (tilt or CFrame.identity), color, material, solid, Enum.PartType.Ball)
end
function S.rod(parent, name, a, b, radius, color, material, solid)
	local delta = b - a
	local x = delta.Unit
	local reference = if math.abs(x.Y) > 0.95 then Vector3.zAxis else up
	local z = x:Cross(reference).Unit
	return S.part(parent, name, Vector3.new(delta.Magnitude, radius*2, radius*2),
		CFrame.fromMatrix((a+b)/2, x, z:Cross(x), z), color, material, solid, Enum.PartType.Cylinder)
end
function S.disc(parent, name, top, width, length, thickness, color, material, solid, yaw)
	return S.part(parent, name, Vector3.new(thickness, width, length),
		CFrame.new(top - up * thickness/2) * CFrame.Angles(0, yaw or 0, 0) * CFrame.Angles(0, 0, math.pi/2),
		color, material, solid, Enum.PartType.Cylinder)
end
function S.attachment(part, position)
	local a = Instance.new("Attachment")
	a.CFrame, a.Parent = CFrame.new(position or Vector3.zero), part
	return a
end
function S.ropeBetween(a, b, width, color, sag)
	local beam = Instance.new("Beam")
	beam.Name, beam.Attachment0, beam.Attachment1 = "Hemp line", a, b
	beam.Width0, beam.Width1, beam.FaceCamera = width, width, true
	beam.Color, beam.Transparency = ColorSequence.new(color), NumberSequence.new(0)
	beam.CurveSize0, beam.CurveSize1, beam.Segments = sag or 0, -(sag or 0), 6
	beam.Parent = a.Parent
	return beam
end
function S.prompt(part, action, object)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.MaxActivationDistance = action, object, 9
	prompt.RequiresLineOfSight, prompt.HoldDuration = false, 0.18
	prompt.Parent = part
	return prompt
end
function S.lamp(part, color, range, brightness)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = color, range, brightness, false
	light.Parent = part
	return light
end
return S
