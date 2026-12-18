local script = RequiredScript and RequiredScript:lower()

if script == "lib/tweak_data/narrativetweakdata" then
	Hooks:PostHook(NarrativeTweakData, "init", "CBF_FixWrapperJC", function(self)
		if type(self.jobs) ~= "table" then
			return
		end

		for _, job_data in pairs(self.jobs) do
			if type(job_data) == "table" and job_data.jc == nil then
				if type(job_data.variation_wrapper) == "table" then
					for _, entry in ipairs(job_data.variation_wrapper) do
						local ref = type(entry) == "table" and entry.id and self.jobs[entry.id]
						if type(ref) == "table" and type(ref.jc) == "number" then
							job_data.jc = ref.jc
							break
						end
					end
				elseif type(job_data.job_wrapper) == "table" then
					local ref_id = job_data.job_wrapper[1]
					local ref = ref_id and self.jobs[ref_id]
					if type(ref) == "table" and type(ref.jc) == "number" then
						job_data.jc = ref.jc
					end
				end
			end
		end
	end)
elseif script == "lib/managers/menu/contractbrokergui" then
	-- Prevent vanilla DLC check from leaking wrapped/variation/hidden jobs into the broker list
	Hooks:PostHook(ContractBrokerGui, "_create_job_data", "CBF_FilterLeakedVariations", function(self)
		if self._job_filter or type(self._job_data) ~= "table" then
			return
		end

		local function should_keep(entry)
			if type(entry) ~= "table" or not entry.job_id then
				return false
			end

			local job_tweak = entry.job_tweak
			local contact_tweak = entry.contact_tweak

			if tweak_data.narrative:is_wrapped_to_job(entry.job_id) then
				return false
			end

			if type(job_tweak) == "table" and job_tweak.variation then
				return false
			end

			if not contact_tweak or contact_tweak.hidden then
				return false
			end

			return true
		end

		local filtered_jobs = {}
		local filtered_contacts = {}

		for _, entry in ipairs(self._job_data) do
			if should_keep(entry) then
				table.insert(filtered_jobs, entry)
				if entry.contact then
					filtered_contacts[entry.contact] = filtered_contacts[entry.contact] or {}
					table.insert(filtered_contacts[entry.contact], entry)
				end
			end
		end

		self._job_data = filtered_jobs
		self._contact_data = filtered_contacts
	end)

	-- Guard perform_standard_sort against any nil jc or date_value comparison
	function ContractBrokerGui.perform_standard_sort(x, y)
		if x.enabled ~= y.enabled then
			return x.enabled
		end

		if x.is_new and y.is_new then
			local dx = type(x.date_value) == "number" and x.date_value or 0
			local dy = type(y.date_value) == "number" and y.date_value or 0
			if dx ~= dy then
				return dx < dy
			end
		elseif x.is_new and not y.is_new then
			return true
		elseif not x.is_new and y.is_new then
			return false
		end

		local job_tweak_x = tweak_data.narrative:job_data(x.job_id)
		local job_tweak_y = tweak_data.narrative:job_data(y.job_id)
		local string_x = managers.localization:to_upper_text(job_tweak_x and job_tweak_x.name_id or "")
		local string_y = managers.localization:to_upper_text(job_tweak_y and job_tweak_y.name_id or "")
		local ids_x = Idstring(string_x)
		local ids_y = Idstring(string_y)

		if ids_x ~= ids_y then
			return string_x < string_y
		end

		local jc_x = job_tweak_x and job_tweak_x.jc or 0
		local jc_y = job_tweak_y and job_tweak_y.jc or 0

		if jc_x ~= jc_y then
			return jc_x <= jc_y
		end

		return false
	end
end
