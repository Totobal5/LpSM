#export LPSM_LOG_ALERTS, LPSM_LOG_ERRORS, LPSM_FATAL_ERRORS, LPSM_VERSION, LPSM_DEFAULT_STATE, LPSM_HISTORY_LENGTH
#export LpSM, LpSMEx

/// @ignore [MAJOR.MINOR.PATCH]
#macro LPSM_VERSION		"1.0.0"

/// @ignore Write library alerts to the debug output. (Default: true)
#macro LPSM_LOG_ALERTS  false

/// @ignore Write internal library errors to the debug output. (Default: true)
#macro LPSM_LOG_ERRORS  false

/// @ignore Make internal library errors fatal. (Default: true)
#macro LPSM_FATAL_ERRORS false

/// @ignore Tip: use Kebab-Case for state names (e.g. "Idle", "Walking-Fast", etc) to improve readability in traces and debugging.
#macro LPSM_DEFAULT_STATE   "Not-Started"

/// @ignore Default history length for state transitions. Set to `infinity` for unlimited history.
#macro LPSM_HISTORY_LENGTH  50

__lpsm_alert($"Lpsm::Version {__LPSM_VERSION}, Debug: {LPSM_LOG_ALERTS}, Error: {LPSM_LOG_ERRORS}");
__lpsm_alert($"Lpsm::Made by toto (C.A).");

