/// @ignore
/// @desc Prints trace messages when `__LPSM_TRACE_ALERT` is active.
function __lpsm_trace(_txt)
{
    if (__LPSM_TRACE_ALERT) show_debug_message($"Lpsm Alert:: {_txt}");
}

/// @ignore
/// @desc Prints error messages when `__LPSM_TRACE_ERROR` is active.
function __lpsm_error(_txt)
{
    if (__LPSM_TRACE_ERROR) show_debug_message($"Lpsm Error:: {_txt}");
}