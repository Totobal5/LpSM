/// @ignore
/// @desc Prints alert messages when `LPSM_LOG_ALERTS` is active.
/// @param {String} message The alert message to display.
function __lpsm_alert(_msg)
{
	if (LPSM_LOG_ALERTS)
	{
		var _origin = ytrace_origin;
		show_debug_message($"LpSM Alert:: {_origin}: {_msg}");
	}
}

/// @ignore
/// @desc Prints error messages when `LPSM_LOG_ERRORS` is active. If `LPSM_FATAL_ERRORS` is true, the game will crash on errors. Otherwise, errors will be logged but the game will continue.
/// @param {String} message The error message to display.
function __lpsm_error(_msg)
{	
	if (LPSM_LOG_ERRORS)
	{
		var _origin = ytrace_origin;
		show_debug_message($"LpSM Error:: {_origin}: {_msg}");
	}

	if (LPSM_FATAL_ERRORS)
	{
		var _origin = ytrace_origin;
		show_error($"LpSM Fatal Error:: {_origin}: {_msg}", true);
	}
}