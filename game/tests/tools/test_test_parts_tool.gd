extends TestCase
## Static verification of tools/test_parts.ps1 (T-284).
## Never launches Godot subprocesses or touches the shared Godot lock.

const TOOL_SCRIPT_PATH := "res://../tools/test_parts.ps1"
const TEST_ROOT := "res://tests"
const BASE_TEST_CLASS := "res://tests/test_case.gd"


func test_default_parts_cover_all_tests_exactly_once() -> void:
	var source := _read_tool_script()
	var parts := _extract_default_parts(source)
	assert_false(parts.is_empty(), "test_parts.ps1 must declare $DefaultParts")

	var seen_parts: Dictionary = {}
	for part: String in parts:
		assert_false(seen_parts.has(part), "duplicate part in $DefaultParts: " + part)
		seen_parts[part] = 0

	var test_files := _find_test_files(TEST_ROOT)
	assert_false(test_files.is_empty(), "res://tests must contain test_*.gd files")

	for path: String in test_files:
		var matched: PackedStringArray = []
		for part: String in parts:
			if path.contains(part):
				matched.append(part)
				seen_parts[part] = int(seen_parts[part]) + 1
		assert_eq(
			matched.size(),
			1,
			"test file must match exactly one part (%s matched %s)" % [path, ", ".join(matched)]
		)

	for part: String in parts:
		assert_true(
			int(seen_parts[part]) > 0,
			"every declared part must match at least one test file: " + part
		)


func test_t267_is_isolated_part() -> void:
	var source := _read_tool_script()
	var parts := _extract_default_parts(source)
	assert_true("levels/test_t267" in parts, "$DefaultParts must include isolated levels/test_t267")

	var test_files := _find_test_files(TEST_ROOT)
	var t267_matched: PackedStringArray = []
	for path: String in test_files:
		if path.contains("levels/test_t267"):
			t267_matched.append(path)
			assert_true(
				path.get_file().begins_with("test_t267"),
				"levels/test_t267 must only match test_t267* files: " + path
			)
		if path.get_file().begins_with("test_t267"):
			for part: String in parts:
				if part != "levels/test_t267":
					assert_false(
						path.contains(part),
						"test_t267 file must not match other part %s: %s" % [part, path]
					)
	assert_true(
		"res://tests/levels/test_t267_a30.gd" in t267_matched,
		"levels/test_t267 must cover test_t267_a30.gd"
	)
	assert_true(
		"res://tests/levels/test_t267_cctv.gd" in t267_matched,
		"levels/test_t267 must cover test_t267_cctv.gd"
	)


func test_lock_uses_createnew_and_releases_in_finally() -> void:
	var source := _read_tool_script()
	assert_true(
		source.contains("GODOT_DANG_CHAY.txt"),
		"default Godot lock path must point to GODOT_DANG_CHAY.txt"
	)
	assert_true(
		source.contains("FileMode]::CreateNew"),
		"lock acquisition must use FileMode::CreateNew"
	)
	assert_true(
		source.contains("Start-Sleep -Seconds 10"),
		"lock wait loop must re-check every 10 seconds"
	)
	assert_true(
		source.contains("game/default_bus_layout.tres"),
		"script must restore game/default_bus_layout.tres if Godot modifies it"
	)

	var finally_blocks := _extract_finally_blocks(source)
	assert_false(finally_blocks.is_empty(), "script must contain finally blocks")
	var releases_lock_in_finally := false
	for block: String in finally_blocks:
		if block.contains("$lockAcquired") and block.contains("Remove-Item") and block.contains("$LockPath"):
			releases_lock_in_finally = true
			break
	assert_true(
		releases_lock_in_finally,
		"script must release $LockPath (guarded by $lockAcquired) inside a finally block"
	)


func test_script_exposes_required_options_and_usage_header() -> void:
	var source := _read_tool_script()
	var param_index := source.find("param(")
	assert_true(param_index > 0, "usage comment block must appear at top of script before param(")
	var header := source.substr(0, param_index)
	for token: String in [".SYNOPSIS", "-Only", "-From", "-Resume", "-Check", "-SuggestParts"]:
		assert_true(header.contains(token), "usage header must document " + token)
	for param_decl: String in ["[switch]$Check", "[string]$From", "[string]$Resume", "[string[]]$Only", "[switch]$SuggestParts"]:
		assert_true(source.contains(param_decl), "param block must declare " + param_decl)


func _read_tool_script() -> String:
	assert_true(FileAccess.file_exists(TOOL_SCRIPT_PATH), "tools/test_parts.ps1 must exist")
	var text := FileAccess.get_file_as_string(TOOL_SCRIPT_PATH)
	assert_false(text.is_empty(), "tools/test_parts.ps1 must not be empty")
	return text


func _extract_default_parts(source: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var in_list := false
	for raw_line: String in source.split("\n"):
		var line := raw_line.strip_edges()
		if not in_list:
			if line.begins_with("$DefaultParts = @("):
				in_list = true
			continue
		if line == ")":
			break
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("'") and line.ends_with("'") and line.length() >= 2:
			out.append(line.substr(1, line.length() - 2))
	return out


func _find_test_files(dir_path: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for sub: String in DirAccess.get_directories_at(dir_path):
		out.append_array(_find_test_files(dir_path.path_join(sub)))
	for file: String in DirAccess.get_files_at(dir_path):
		if file.begins_with("test_") and file.ends_with(".gd"):
			var full := dir_path.path_join(file)
			if full != BASE_TEST_CLASS:
				out.append(full)
	out.sort()
	return out


func _extract_finally_blocks(source: String) -> PackedStringArray:
	var blocks: PackedStringArray = []
	var search_from := 0
	var length := source.length()
	while search_from < length:
		var idx := source.find("finally", search_from)
		if idx < 0:
			break
		var before_ok := idx == 0 or not _is_ident_char(source.substr(idx - 1, 1))
		var after_idx := idx + 7
		var after_ok := after_idx >= length or not _is_ident_char(source.substr(after_idx, 1))
		if not (before_ok and after_ok):
			search_from = after_idx
			continue
		var cursor := after_idx
		while cursor < length and source.substr(cursor, 1) in [" ", "\t", "\r", "\n"]:
			cursor += 1
		if cursor >= length or source.substr(cursor, 1) != "{":
			search_from = after_idx
			continue
		var start_brace := cursor
		var depth := 0
		var in_single := false
		var in_double := false
		var in_comment := false
		while cursor < length:
			var ch := source.substr(cursor, 1)
			if in_comment:
				if ch == "\n":
					in_comment = false
				cursor += 1
				continue
			if in_single:
				if ch == "'":
					if cursor + 1 < length and source.substr(cursor + 1, 1) == "'":
						cursor += 2
						continue
					in_single = false
				cursor += 1
				continue
			if in_double:
				if ch == "`" and cursor + 1 < length:
					cursor += 2
					continue
				if ch == "\"":
					in_double = false
				cursor += 1
				continue
			if ch == "#":
				in_comment = true
			elif ch == "'":
				in_single = true
			elif ch == "\"":
				in_double = true
			elif ch == "{":
				depth += 1
			elif ch == "}":
				depth -= 1
				if depth == 0:
					blocks.append(source.substr(start_brace, cursor - start_brace + 1))
					cursor += 1
					break
			cursor += 1
		search_from = cursor
	return blocks


func _is_ident_char(ch: String) -> bool:
	if ch.is_empty():
		return false
	var code := ch.unicode_at(0)
	return (
		(code >= 48 and code <= 57)
		or (code >= 65 and code <= 90)
		or (code >= 97 and code <= 122)
		or ch == "_"
	)
