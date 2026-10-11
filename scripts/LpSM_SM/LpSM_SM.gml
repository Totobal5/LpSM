/// @desc Simple finite-state machine constructor. Use `Add(name, on_enter, on_leave)` to register states, `Start(state)` to start, and `Change(state, force=false)` to transition. 
/// When `force` is true, the machine will re-enter the same state (re-executing `on_leave` + `on_enter`).
/// @param {Struct,Instance} [target=other] The context (target) to bind state callbacks to. Used via `method(target, handler)`.
function LpSM(_target=other) constructor 
{
	#region PRIVATE API

	/// @ignore
	/// @type {Struct.__Lpss}
	/// @desc The default state.
	static __default_state = new __Lpss(LPSM_DEFAULT_STATE, undefined, undefined);
	
	/// @ignore
	/// @type {Id.Instance, Struct}
	/// @desc The target context for state callbacks.
	__target = _target;

	/// @ignore
	/// @type {Array<String>}
	/// @desc Array of state names in the order they were added.
	__states_arr = [];

	/// @ignore
	/// @type {Struct<String, Struct.__Lpss>}
	/// @desc Struct mapping state names to their corresponding state structs.
	__states_str = {};
	
	/// @ignore
	/// @type {Struct.__Lpss}
	/// @desc The current state struct.
	__current = __default_state;

	/// @ignore
	/// @type {Struct.__Lpss}
	/// @desc The previous state struct.
	__previous = __default_state;

	/// @ignore
	/// @type {String}
	/// @desc The name of the current state.
	__current_name = LPSM_DEFAULT_STATE;

	/// @ignore
	/// @type {Function}
	/// @desc Default callback for `OnEnter` when a state does not provide one.
	/// @param {Struct.__Lpss} current The state being entered.
	/// @param {Struct.__Lpss} previous The state being left.
	__OnEnterDefault = undefined;

	/// @ignore
	/// @type {Function}
	/// @desc Default callback for `OnLeave` when a state does not provide one.
	/// @param {Struct.__Lpss} current The state being left.
	/// @param {Struct.__Lpss} to The state being entered.
	__OnLeaveDefault = undefined;
	
	#endregion

	#region PUBLIC API

	/// @desc Attempts to transition the state machine to the given state. The state parameter may be either a state name or number.
	/// @param {String,Real} state State name or index to start.
	static Start = function(_state)
	{
		// A number was passed (index lookup)
		var _key = _state;
		if (!is_string(_state) ) _key = __states_arr[_state];
		
		// Validate that the state exists
		if (!struct_exists(__states_str, _key) ) 
		{
			__lpsm_error($"Start() - state '{string(_state)}' not found");
			return self;
		}
		
		var _current = __states_str[$ _key];
		__previous = __current;
		__current = _current;
		__current_name = _current.__name;
		
		// Execute the OnEnter callback for the starting state
		__current.__OnEnter(_current, __default_state);
		
		return self;
	}

	/// @desc Adds a new state to the state machine. If a state with the same name already exists, the function logs a trace and does not overwrite it.
	/// @param {String} name Unique identifier for the state (kebab-case recommended).
	/// @param {Function} [on_enter] `function(current, previous)` Optional enter callback invoked when entering the state.
	/// @param {Function} [on_leave] `function(current, to)` Optional leave callback invoked when leaving the state.
	static Add = function(_name, _on_enter, _on_leave)
	{
		/// @ignore
		static __sfn = function() {};
		
		if (struct_exists(__states_str, _name) )
		{ 
			__lpsm_alert($"The state {_name} already exists");
		}
		else
		{
			// If no callbacks are provided, use the default callbacks or a no-op function.
			if (!is_callable(_on_enter) ) _on_enter = method(__target, __OnEnterDefault ?? __sfn);
			if (!is_callable(_on_leave) ) _on_leave = method(__target, __OnLeaveDefault ?? __sfn);
			
			// Create the internal state struct and store it in both the array and struct for lookup.
			var _internal_state = new __Lpss(_name, _on_enter, _on_leave);
			struct_set(__states_str, _name, _internal_state);
			array_push(__states_arr, _name);
			
			__lpsm_alert($"The state {_name} was added");
		}

		return self;
	}
	
	/// @desc Changes the state machine to a new state. Executes the `OnLeave` callback of the current state and the `OnEnter` callback of the target state.
	/// @param {String,Real} state The state to change to. Can be a state name or index.
	/// @param {Bool} [force=false] If true, forces re-entry into the same state and re-executes `OnLeave` and `OnEnter` callbacks.
	static Change = function(_state, _force=false) 
	{
		var _key = _state;
		if (!is_string(_state) ) _key = __states_arr[_state];
		
		// Validar existencia del estado
		if (!struct_exists(__states_str, _key) )
		{
			__lpsm_error($"Change() - target state '{string(_state)}' not found");
			return self;
		}
		
		var _current = __current;
		var _to = __states_str[$ _key];
		
		// Handle change to the same state
		if (_to == _current) 
		{
			if (!_force) 
			{
				__lpsm_alert($"Change ignored (same state) '{_to.__name}'");
				return self;
			} 
			else 
			{
				__lpsm_alert($"Change re-entering '{_to.__name}' (forced) - re-executing OnLeave & OnEnter");
			}
		}
		
		// Execute OnLeave callback on the current state
		__current.__OnLeave(_current, _to);
		__previous = __current;
		
		__current = _to;
		__current_name = _to.__name;
		
		// Execute OnEnter callback on the new state
		__current.__OnEnter(_to, _current);
		
		// Log change
		__lpsm_alert($"Change {_current.__name} to {_to.__name}");
		
		return self;
	}
	
	/// @desc Change to the previous state.
	static ChangePrevious = function()
	{
		var _prev = GetPreviousName();
		
		// If there is no valid previous state, ignore
		if (!struct_exists(__states_str, _prev) )
		{
			__lpsm_alert("ChangePrevious ignored (no previous state available)");
			return self;
		}
		
		return Change(_prev);
	}
	
	/// @desc Returns the current state.
	/// @return {Struct.__Lpss} Current state.
	static GetCurrent = function()
	{
		return __current;
	}
	
	/// @desc Returns the current state's name.
	/// @return {String} Current state name.
	static GetCurrentName = function()
	{
		return __current.__name;
	}
	
	/// @desc Returns the previous state.
	/// @return {Struct.__Lpss} Previous state.
	static GetPrevious = function()
	{
		return __previous;
	}
	
	/// @desc Returns the previous state's name.
	/// @return {String} Previous state name.
	static GetPreviousName = function()
	{
		return __previous.__name;
	}
	
	/// @desc Sets the default callbacks used when `Add` does not receive explicit callbacks.
	/// @param {Function} [on_enter] `function(current, previous)` Default callback for `OnEnter`.
	/// @param {Function} [on_leave] `function(current, to)` Default callback for `OnLeave`.
	static SetDefault = function(_on_enter, _on_leave)
	{
		__OnEnterDefault = _on_enter ?? __OnEnterDefault;
		__OnLeaveDefault = _on_leave ?? __OnLeaveDefault;
		
		return self;
	}	

	/// @desc Returns string for debugging/serialization. 
	/// Example: "LpSM(current=idle, previous=walk, states=[idle,walk,run])"
	/// @return {String} String representation of the LpSM.
	static toString = function()
	{
		var _cur = __current.__name ?? string(__current);
		var _prev = __previous.__name ?? string(__previous);
		
		var _len = array_length(__states_arr);
		var _s = "[";
		var _i = 0; repeat(_len)
		{
			_s += string(__states_arr[_i]);
			if (_i < _len - 1) _s += ", ";
			
			_i++;
		}
		_s += "]";
		
		return $"LpSM(current={_cur}, previous={_prev}, states={_s})";
	}

	#endregion
}

/// @ignore
/// @desc Internal structure representing a state.
/// @param {String} [name] State name.
/// @param {Function} [on_enter] Callback executed on enter: `function(current, previous) {}`
/// @param {Function} [on_leave] Callback executed on leave: `function(current, to) {}`
function __Lpss(_name, _on_enter, _on_leave) constructor
{
	/// @ignore
	/// @type {Real}
	/// @desc Unique identifier for the state instance.
	static __counter = 0;

	/// @ignore
	/// @type {String}
	/// @desc The name of the state.
	__name = _name ?? LPSM_DEFAULT_STATE + string(__counter++);

	/// @ignore
	/// @type {Function}
	/// @desc Callback executed when entering the state. Signature: `function(current, previous) {}`.
	/// @param {Struct.__Lpss} current The state being entered.
	/// @param {Struct.__Lpss} previous The state being left.
	/// @param {Struct, Undefined} [data] Optional payload data passed during the transition.
	__OnEnter = _on_enter;

	/// @ignore
	/// @type {Function}
	/// @desc Callback executed when leaving the state. Signature: `function(current, to) {}`.
	/// @param {Struct.__Lpss} current The state being left.
	/// @param {Struct.__Lpss} to The state being entered.
	/// @param {Struct, Undefined} [data] Optional payload data passed during the transition.
	__OnLeave = _on_leave;
}