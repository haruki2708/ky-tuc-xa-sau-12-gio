extends Node
## Headless test runner. Usage (from repo root): tools/test.ps1
## Exit code 0 = all passed, 1 = failures. Optional filter via user arg:
##   godot --headless --path game res://tests/run_tests.tscn -- --filter=player
## Optional ordered file list (comma-separated, runs in exact order):
##   godot --headless --path game res://tests/run_tests.tscn -- --files=levels/test_t266_room407.gd,levels/test_t267_a30.gd

const TEST_ROOT := "res://tests"


func _ready() -> void:
	# Root is still setting up children during _ready; tests need to add nodes.
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	var filter := parse_filter_arg(args)
	var requested_files := parse_files_arg(args)
	var discovered := _find_tests(TEST_ROOT)
	discovered.sort()
	var files := discovered
	if not requested_files.is_empty():
		var resolved := resolve_file_list(discovered, requested_files)
		var errors: PackedStringArray = resolved["errors"]
		if not errors.is_empty():
			for err: String in errors:
				print("  FAIL run_tests.gd: " + err)
			print("RESULT: 0 passed, %d failed" % errors.size())
			get_tree().quit(1)
			return
		files = resolved["files"]
	var passed := 0
	var failed := 0
	for path in files:
		if requested_files.is_empty() and filter != "" and not path.contains(filter):
			continue
		var script: GDScript = load(path)
		for method in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"):
				continue
			var test: TestCase = script.new()
			test.tree = get_tree()
			await test.before_each()
			await test.call(name)
			await test.after_each()
			if test.failures.is_empty():
				passed += 1
				print("  PASS %s::%s" % [path.get_file(), name])
			else:
				failed += 1
				print("  FAIL %s::%s" % [path.get_file(), name])
				for f in test.failures:
					print("       - " + f)
	print("RESULT: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


static func parse_filter_arg(args: PackedStringArray) -> String:
	for arg in args:
		if arg.begins_with("--filter="):
			return arg.trim_prefix("--filter=")
	return ""


static func parse_files_arg(args: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = []
	for arg in args:
		if arg.begins_with("--files="):
			for raw in arg.trim_prefix("--files=").split(",", false):
				var token := raw.strip_edges().replace("\\", "/")
				if not token.is_empty():
					out.append(token)
	return out


static func resolve_file_list(discovered: PackedStringArray, requested: PackedStringArray) -> Dictionary:
	var files: PackedStringArray = []
	var errors: PackedStringArray = []
	for raw_token in requested:
		var token := raw_token.strip_edges().replace("\\", "/")
		if token.begins_with("game/"):
			token = token.trim_prefix("game/")
		var rooted := token if token.begins_with("res://") else ("res://" + token if token.begins_with("tests/") else TEST_ROOT.path_join(token))
		var exact: PackedStringArray = []
		for path in discovered:
			if path == token or path == rooted:
				exact.append(path)
		if exact.size() == 1:
			files.append(exact[0])
			continue
		var suffix: PackedStringArray = []
		for path in discovered:
			if path.ends_with("/" + token):
				suffix.append(path)
		if suffix.size() == 1:
			files.append(suffix[0])
		elif suffix.is_empty():
			errors.append("Unknown test file in --files: " + raw_token)
		else:
			errors.append("Ambiguous test file in --files (%s -> %s)" % [raw_token, ", ".join(suffix)])
	return {"files": files, "errors": errors}


func _find_tests(dir_path: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for sub in DirAccess.get_directories_at(dir_path):
		out.append_array(_find_tests(dir_path.path_join(sub)))
	for file in DirAccess.get_files_at(dir_path):
		if file.begins_with("test_") and file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
	return out
