extends SceneTree
## Loading card (G1, hand play 12-08): the finale's card sat 110 s on a software renderer because the wait wanted a frame under 150 ms and none ever came.
## A steady slow frame ends the wait once the card has been up 3 s; a build frame (seconds) never does; and the line under the card changes as time passes.

func _initialize() -> void:
	var T := Truth.new()
	GridUi.load_strings()
	T.check(GridLoading.is_quick(16, 0) and GridLoading.is_quick(149, 500), "a fast frame is quick at any time")
	T.check(not GridLoading.is_quick(250, 1000), "a 250 ms frame is not quick in the first seconds (the build may still be going)")
	T.check(GridLoading.is_quick(250, 3500), "a steady 250 ms frame is quick after 3 s (software renderer)")
	T.check(not GridLoading.is_quick(2500, 60000), "a seconds-long build frame is never quick")
	T.check(not GridLoading.is_quick(400, 60000), "400 ms is the limit")
	var seen := {}
	for ms in range(0, 12000, 1000): seen[GridLoading.progress_text(ms)] = true
	T.check(seen.size() >= 4, "the line under the card changes as the build goes on (%d different lines in 12 s)" % seen.size())
	T.check(GridLoading.progress_text(500) == TranslationServer.translate("UI_LOADING") and GridLoading.progress_text(5000).contains("5 s"), "it starts plain and then counts the seconds (%s)" % GridLoading.progress_text(5000))
	T.finish("GRID-LOADING-TRUTH", self)
