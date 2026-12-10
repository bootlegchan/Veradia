extends SceneTree
## Standalone Layer 1 verification entry point.
## Run headless via: godot --headless --script res://tests/test_layer1_core.gd


func _initialize() -> void:
	var verifier: Layer1Verifier = Layer1Verifier.new()
	var report: Layer1Verifier.VerificationReport = verifier.run_all()

	if report.passed:
		print("ALL LAYER 1 TESTS PASSED")
		quit(0)
	else:
		printerr("LAYER 1 TESTS FAILED (%d failures):" % report.failures.size())
		for msg: String in report.failures:
			printerr("  - %s" % msg)
		quit(1)
