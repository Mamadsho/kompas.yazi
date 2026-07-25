--- @since 26.5.6

local M = {}

local function cache_for(job)
	local cache = ya.file_cache(job)
	return cache and Url(tostring(cache) .. ".tiff")
end

function M:preload(job)
	local cache = cache_for(job)
	if not cache or fs.cha(cache) then
		return true
	end

	local child, err = Command("7z")
		:arg({ "e", "-so", tostring(job.file.path), "Preview" })
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()
	if not child then
		return false, Err("Failed to start `7z`: %s", err)
	end

	local output, wait_err = child:wait_with_output()
	if not output then
		return false, Err("Failed to read `7z` output: %s", wait_err)
	elseif not output.status.success then
		return false, Err("`7z` exited with code %s: %s", output.status.code, output.stderr)
	end

	local raw = output.stdout
	local le = raw:find("II*\0", 1, true)
	local be = raw:find("MM\0*", 1, true)
	local start = le and be and math.min(le, be) or le or be
	if not start or start > 64 then
		return false, Err("KOMPAS Preview does not contain a TIFF header")
	end

	local ok, create_err = fs.create("dir_all", cache.parent)
	if not ok then
		return false, Err("Failed to create preview cache directory: %s", create_err)
	end

	local written, write_err = fs.write(cache, raw:sub(start))
	if not written then
		return false, Err("Failed to create preview cache: %s", write_err)
	end
	return true
end

function M:peek(job)
	local cache = cache_for(job)
	if not cache then
		return
	end

	local ok, err = self:preload(job)
	if not ok then
		return ya.preview_widget(job, err)
	end

	local _, image_err = ya.image_show(cache, job.area)
	ya.preview_widget(job, image_err)
end

function M:seek() end

return M
