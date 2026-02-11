/// @desc Simple finite-state machine constructor. Use `Add(name, on_enter, on_leave)` to register states, `Start(state)` to start, and `Change(state, force=false)` to transition. 
/// When `force` is true, the machine will re-enter the same state (re-executing `on_leave` + `on_enter`).
/// .
/// `var fsm = new LpSM(self)`
///     `.Add("idle", on_enter_idle, on_leave_idle)`
///     `.Add("walk", on_enter_walk, on_leave_walk)`
///     `.Start("idle");`
/// @param {Struct,Instance} [target=other] The context (target) to bind state callbacks to. Used via `method(target, handler)`.
function LpSM(_target=other) constructor 
{
	/// @ignore
	static __default_state = new __Lpss(__LPSM_DEFAULT_STATE, undefined, undefined);
	
	/// @ignore
	target = _target;
	/// @ignore
	states_arr = [];
	/// @ignore
	states_str = {};
	
	/// @ignore
	current = __default_state;
	/// @ignore
	previous = __default_state;
	/// @ignore
	current_name = __LPSM_DEFAULT_STATE;

    /// @ignore
    OnEnterDefault = undefined;
    /// @ignore
    OnLeaveDefault = undefined;
    
    /// @desc Adds a new state to the state machine. Handlers are bound to the configured target via `method(target, handler)` before being stored. The state is recorded in internal struct and array. 
    /// If a state with the same name already exists, the function logs a trace and does not overwrite it.
	/// @param {String} name Unique identifier for the state (kebab-case recommended).
	/// @param {Function} on_enter `function(current, previous)` Optional enter callback invoked when entering the state. If omitted, uses default callback if defined, otherwise a no-op.
	/// @param {Function} on_leave `function(current, to)` Optional leave callback invoked when leaving the state. If omitted, uses default callback if defined, otherwise a no-op.
    /// @return {Struct.Lpsm} Returns `self`.
	static Add = function(_name, _on_enter, _on_leave)
	{
		/// @ignore
		static __sfn = function() {};
        
		if (struct_exists(states_str, _name) )
		{ 
            __lpsm_trace($"The state {_name} already exists");
		}
		else
		{
			if (is_undefined(_on_enter) )
			{
				if (!is_undefined(OnEnterDefault) ) {_on_enter = OnEnterDefault; } else {_on_enter = __sfn; }
			}
            
			if (is_undefined(_on_leave) )
			{
				if (!is_undefined(OnLeaveDefault) ) {_on_leave = OnLeaveDefault; } else {_on_leave = __sfn; }
			}
            
			struct_set(states_str, _name, new __Lpss(_name, method(target, _on_enter), method(target, _on_leave) ) );
			array_push(states_arr, _name);
            
			// Log
			__lpsm_trace($"The state {_name} was added");
		}

		return self;
	}
	
	/// @desc Attempts to transition the state machine to the given state. The state parameter may be either a state name or number. 
    /// On success, previous/current are updated and the state's on_enter handler is invoked.
	/// @param {String,Real} state - State name or index to start.
    /// @return {Struct.Lpsm} Returns `self`.
	static Start = function(_state)
	{
		// A number was passed (index lookup)
		var _key = _state;
		if (!is_string(_state) ) _key = states_arr[_state];
		
		// Validate that the state exists
		if (!struct_exists(states_str, _key) ) 
        {
			__lpsm_error($"Start() - state '{string(_state)}' not found");
			return self;
		}
		
		var _current = states_str[$ _key];
		previous = current;
		current = _current;
		current_name = _current.name;
		
		current.OnEnter(_current, __default_state);
        
		return self;
	}
	
	/// @param {string,real} state
	/// @param {bool} [force] If true, will re-enter same state (re-execute on_leave & on_enter)
    /// @return {Struct.Lpsm} Returns `self`.
	static Change = function(_state, _force=false) 
	{
		var _key = _state;
		if (!is_string(_state) ) _key = states_arr[_state];
		
		// Validar existencia del estado
		if (!struct_exists(states_str, _key) )
        {
			__lpsm_error($"Change() - target state '{string(_state)}' not found");
			return self;
		}
		
		var _current = current;
		var _to = states_str[$ _key];
		
		// Handle change to the same state
		if (_to == _current) 
        {
			if (!(_force) ) 
            {
                __lpsm_trace($"Change ignored (same state) '{_to.name}'");
				return self;
			} 
            else 
            {
				__lpsm_trace($"Change re-entering '{_to.name}' (forced) - re-executing on_leave & on_enter");
			}
		}
		
		// Execute on_leave callback on the current state
		current.OnLeave(_current, _to);
		previous = current;
		
		current =       _to;
		current_name =  _to.name;
		
		// Execute on_enter callback on the new state
		current.OnEnter(_to, _current);
		
		// Log change
		__lpsm_trace($"Change {_current.name} to {_to.name}");
		
		return self;
	}
	
	/// @desc Change to the previous state.
    /// @return {Struct.Lpsm} Returns `self`.
	static ChangePrevious = function()
	{
		var _prev = GetPreviousName();
        
		// If there is no valid previous state, ignore
		if (!struct_exists(states_str, _prev) )
        {
            __lpsm_trace("ChangePrevious ignored (no previous state available)");
			return self;
		}
        
		return Change(_prev);
	}
	
	/// @desc Returns the current state (Lpss struct).
	/// @return {Struct.__Lpss} Current state.
	static GetCurrent = function()
	{
		return current;
	}
	
	/// @desc Returns the current state's name.
	/// @return {String} Current state name.
	static GetCurrentName = function()
	{
		return current.name;
	}
	
	/// @desc Returns the previous state (Lpss struct).
	/// @return {Struct.__Lpss} Previous state.
	static GetPrevious = function()
	{
		return previous;
	}
	
	/// @desc Returns the previous state's name.
	/// @return {String} Previous state name.
	static GetPreviousName = function()
	{
		return previous.name;
	}
	
    /// @desc Sets the default callbacks used when `Add` does not receive explicit callbacks.
    /// @param {Function} [on_enter] `function(current, previous)` Default callback for `OnEnter`.
    /// @param {Function} [on_leave] `function(current, to)` Default callback for `OnLeave`.
    /// @return {Struct.Lpsm} Returns `self`.
    static SetDefault = function(_on_enter, _on_leave)
    {
        OnEnterDefault = _on_enter ?? OnEnterDefault;
        OnLeaveDefault = _on_leave ?? OnLeaveDefault;
        
        return self;
    }	

    /// @desc Returns a concise string representation for debugging/serialization. 
    /// Example: "LpSM(current=idle, previous=walk, states=[idle,walk,run])"
    /// @return {String} 
    static toString = function()
    {
        var _cur = current.name ?? string(current);
        var _prev = previous.name ?? string(previous);
        
        var _len = array_length(states_arr);
        var _s = "[";
        var _i = 0; repeat(_len) 
        {
            _s += string(states_arr[_i]);
            if (_i < _len - 1) _s += ", ";
            
            _i++;
        }
        _s += "]";
        
        return $"LpSM(current={_cur}, previous={_prev}, states={_s})";
    }
}

/// @ignore
/// @desc Internal structure representing a state.
/// @param {String} [name] State name.
/// @param {Function} [on_enter] Callback executed on enter: function(current, previous) {}
/// @param {Function} [on_leave] Callback executed on leave: function(current, to) {}
function __Lpss(_name=".", _on_enter, _on_leave) constructor
{
	name = _name;
	OnEnter =  _on_enter;
	OnLeave =  _on_leave;
}