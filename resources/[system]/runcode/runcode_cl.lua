ramp.RegisterNetEvent('runcode:gotSnippet', function(id, lang, code)
	local res, err = RunCode(lang, code)

	if not err and type(res) == 'table' then
		res = json.encode(res)
	end

	ramp.TriggerServerEvent('runcode:gotResult', id, res, err)
end)
