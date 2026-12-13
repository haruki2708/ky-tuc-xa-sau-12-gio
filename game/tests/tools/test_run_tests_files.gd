extends TestCase
## Static verification of run_tests.gd --files= ordered selection (T-287).
## Never launches Godot subprocesses or instantiates scenes.

const RUNNER := preload("res://tests/run_tests.gd")
const RUNNER_PATH := "res://tests/run_tests.gd"


func test_parse_filter_and_files_args() -> void:
	assert_eq(RUNNER.parse_filter_arg(PackedStringArray(["--filter=levels/test_t267"])), "levels/test_t267")
	assert_eq(RUNNER.parse_filter_arg(PackedStringArray(["--files=a.gd,b.gd"])), "")
	assert_eq(
		RUNNER.parse_files_arg(PackedStringArray(["--files=levels/test_t266_room407.gd, levels\\test_t267_a30.gd "])),
		PackedStringArray(["levels/test_t266_room407.gd", "levels/test_t267_a30.gd"]),
		"parses comma-separated list, trims spaces and normalizes slashes"
	)
	assert_eq(
		RUNNER.parse_files_arg(PackedStringArray(["--filter=tools"])),
		PackedStringArray([]),
		"leaves --files empty when only --filter is passed"
	)


func test_resolve_file_list_preserves_exact_order_and_formats() -> void:
	var discovered := PackedStringArray([
		"res://tests/core/test_core.gd",
		"res://tests/levels/test_t266_room407.gd",
		"res://tests/levels/test_t267_a30.gd",
	])
	var requested := PackedStringArray([
		"test_t267_a30.gd",
		"levels/test_t266_room407.gd",
		"res://tests/core/test_core.gd",
		"game/tests/levels/test_t267_a30.gd",
	])
	var resolved: Dictionary = RUNNER.resolve_file_list(discovered, requested)
	assert_eq(resolved["errors"], PackedStringArray([]), "valid tokens resolve without error")
	assert_eq(
		resolved["files"],
		PackedStringArray([
			"res://tests/levels/test_t267_a30.gd",
			"res://tests/levels/test_t266_room407.gd",
			"res://tests/core/test_core.gd",
			"res://tests/levels/test_t267_a30.gd",
		]),
		"keeps exact requested order including reverse alphabetical and duplicates"
	)


func test_resolve_file_list_reports_missing_and_ambiguous_tokens() -> void:
	var discovered := PackedStringArray([
		"res://tests/a/test_dup.gd",
		"res://tests/b/test_dup.gd",
	])
	var missing: Dictionary = RUNNER.resolve_file_list(discovered, PackedStringArray(["test_missing.gd"]))
	assert_eq((missing["files"] as PackedStringArray).size(), 0)
	assert_eq((missing["errors"] as PackedStringArray).size(), 1, "unknown file reports error")

	var ambiguous: Dictionary = RUNNER.resolve_file_list(discovered, PackedStringArray(["test_dup.gd"]))
	assert_eq((ambiguous["files"] as PackedStringArray).size(), 0)
	assert_eq((ambiguous["errors"] as PackedStringArray).size(), 1, "ambiguous basename reports error")

	var disambiguated: Dictionary = RUNNER.resolve_file_list(discovered, PackedStringArray(["b/test_dup.gd", "a/test_dup.gd"]))
	assert_eq(disambiguated["errors"], PackedStringArray([]))
	assert_eq(
		disambiguated["files"],
		PackedStringArray(["res://tests/b/test_dup.gd", "res://tests/a/test_dup.gd"])
	)


func test_runner_preserves_filter_mode_and_supports_files_option() -> void:
	var source := FileAccess.get_file_as_string(RUNNER_PATH)
	assert_true(source.contains("--filter="), "runner keeps --filter= support")
	assert_true(source.contains("--files="), "runner exposes --files= option")
	assert_true(source.contains("requested_files.is_empty() and filter != \"\" and not path.contains(filter)"),
		"existing --filter= substring behavior stays intact when --files= is absent")
