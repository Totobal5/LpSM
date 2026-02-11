/// @ignore [MAJOR.MINOR.PATCH]
#macro __LPSM_VERSION		"2.0.0"
/// @ignore
#macro __LPSM_TRACE_ALERT	false
/// @ignore
#macro __LPSM_TRACE_ERROR	false
/// @ignore Tip: use Kebab-Case for state names (e.g. "Idle", "Walking-Fast", etc) to improve readability in traces and debugging.
#macro __LPSM_DEFAULT_STATE "Not-Started"
/// @ignore Default history length for state transitions. Set to -1 for unlimited history.
#macro __LPSM_HISTORY_LENGTH 50

show_debug_message($"Lpsm::Version {__LPSM_VERSION}, Trace: {__LPSM_TRACE_ALERT}, Error: {__LPSM_TRACE_ERROR}");
show_debug_message($"Lpsm::Made by toto.");