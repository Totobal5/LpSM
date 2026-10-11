/// @desc Extended finite-state machine constructor that inherits from LpSM and adds advanced features.
/// @param {Struct,Instance} [target=other] The context (target) to bind state callbacks to. Used via `method(target, handler)`.
function LpSMEx(_target=other) : LpSM(_target) constructor 
{
	#region PRIVATE API
	/// @ignore
	/// @type {Real}
	/// @desc The current state's age in frames.
	__state_age = 0;

	/// @ignore
	/// @type {Array<String>}
	/// @desc Array of previously visited state names, in chronological order.
	__history_arr = [];

	/// @ignore
	/// @type {Real}
	/// @desc Maximum number of states to keep in history. Set to -1 for unlimited history.
	__history_limit = LPSM_HISTORY_LENGTH;

	/// @ignore
	/// @type {Array<Struct.__Lpss>}
	/// @desc Stack of state snapshots for push/pop functionality.
	__state_stack = [];

	/// @ignore
	/// @type {String,Undefined}
	/// @desc Queued state name for deferred transitions.
	__queued_state = undefined;

	/// @ignore
	/// @type {Struct,Undefined}
	/// @desc Queued payload data for the queued state transition.
	__queued_data = undefined;

	/// @ignore
	/// @type {Struct,Undefined}
	/// @desc Last payload data passed during a state transition.
	__last_transition_data = undefined;

	/// @ignore
	/// @desc Adds the state to history array, respecting the limit.
	/// @param {String} state_name The name of the state to add to history.
	static __AddToHistory = function(_state_name)
	{
		array_push(__history_arr, _state_name);
		if (__history_limit != infinity && array_length(__history_arr) > __history_limit) { array_delete(__history_arr, 0, 1); }
		
		return self;
	}

	#endregion

	#region PUBLIC API

	/// @desc Attempts to transition the state machine to the given state. The state parameter may be either a state name or number.
	/// On success, previous/current are updated, state_age is reset, and the state's on_enter handler is invoked.
	/// @param {String,Real} state State name or index to start.
	/// @param {Struct,Undefined} [data] Optional payload data to pass with the transition.
	static Start = function(_state, _data = undefined)
	{
		// A number was passed (index lookup)
		var _key = _state;
		if (!is_string(_state) ) _key = __states_arr[_state];
		
		// Validate that the state exists
		if (!struct_exists(__states_str, _key) ) 
		{
			__lpsm_error($"Start() - state '{_state}' not found");
			return self;
		}
		
		var _current = __states_str[$ _key];
		__previous = __current;
		__current = _current;
		__current_name = _current.__name;

		__state_age = 0;
		__last_transition_data = _data;
		__AddToHistory(_current.__name);
		
		// Execute the on_enter callback for the new state
		__current.__OnEnter(_current, __default_state, _data);
		
		return self;
	}
	
	/// @desc Changes the state machine to a new state. Executes the `OnLeave` callback of the current state and the `OnEnter` callback of the target state.
	/// @param {String,Real} state The state to change to. Can be a state name or index.
	/// @param {Bool} [force=false] If true, forces re-entry into the same state and re-executes `OnLeave` and `OnEnter` callbacks.
	/// @param {Struct} [data] Optional payload data to pass with the transition.
	static Change = function(_state, _force=false, _data=undefined) 
	{
		var _key = _state;
		if (!is_string(_state) ) _key = __states_arr[_state];
		
		// Validar existencia del estado
		if (!struct_exists(__states_str, _key) )
		{
			__lpsm_error($"Change() - target state '{_state}' not found");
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
				__lpsm_alert($"Change re-entering '{_to.__name}' (forced) - re-executing on_leave & on_enter");
			}
		}
		
		// Execute on_leave callback on the current state
		__current.__OnLeave(_current, _to, _data);

		// Update previous/current references and reset state age
		__previous = __current;
		__current = _to;
		__current_name = _to.__name;
		__state_age = 0;
		__last_transition_data = _data;
		__AddToHistory(_to.__name);
		
		// Execute on_enter callback on the new state
		__current.__OnEnter(_to, _current, _data);
		
		// Log change
		__lpsm_alert($"Change {_current.__name} to {_to.__name}");
		
		return self;
	}
	
	/// @desc Increments the current state's age by 1. Call this in your Step event to track state duration.
	static UpdateStateAge = function()
	{
		__state_age += 1;
		return self;
	}
	
	/// @desc Returns the current state's age in frames.
	/// @return {Real} Current state age.
	static GetStateAge = function()
	{
		return __state_age;
	}
	
	/// @desc Sets the current state's age to a specific value.
	/// @param {Real} age The new state age value.
	static SetStateAge = function(_age)
	{
		__state_age = _age;
		return self;
	}

	/// @desc Returns payload data from the last transition.
	/// @return {Struct,Undefined} Last transition payload data.
	static GetLastTransitionData = function()
	{
		return __last_transition_data;
	}

	/// @desc Sets payload data for the last transition.
	/// @param {Struct,Undefined} data Payload data to store.
	static SetLastTransitionData = function(_data)
	{
		__last_transition_data = _data;
		return self;
	}
	
	/// @desc Checks if a state was previously visited.
	/// @param {String} state_name The state name to check.
	/// @return {Bool} True if the state was visited, false otherwise.
	static WasInState = function(_state_name)
	{
		return array_contains(__history_arr, _state_name);
	}
	
	/// @desc Returns a previously visited state from history.
	/// @param {Real} [steps_back=1] How many steps back (1 = most recent, 2 = second recent, etc).
	/// @return {String,Undefined} State name or undefined if not found.
	static GetPreviousState = function(_steps_back = 1)
	{
		var _len = array_length(__history_arr);
		var _index = _len - 1 - _steps_back;
		
		return (_index >= 0 && _index < _len) ? __history_arr[_index] : undefined;
	}
	
	/// @desc Returns the complete state history array.
	/// @return {Array<String>} Array of visited state names in chronological order.
	static GetStateHistory = function()
	{
		return variable_clone(__history_arr);
	}
	
	/// @desc Clears the state history.
	static ClearHistory = function()
	{
		array_resize(__history_arr, 0);
		return self;
	}
	
	/// @desc Sets the maximum number of states to keep in history.
	/// @param {Real} limit The new history size limit.
	static SetHistoryLimit = function(_limit)
	{
		if (_limit == infinity)
		{
			__history_limit = infinity;
			return self;
		}

		__history_limit = max(1, _limit);
		
		// Trim history if it exceeds the new limit
		if (array_length(__history_arr) > __history_limit)
		{
			var _excess = array_length(__history_arr) - __history_limit;
			array_delete(__history_arr, 0, _excess);
		}

		return self;
	}
	
	/// @desc Pushes the current state onto the stack and transitions to a new state WITHOUT executing `OnLeave` / `OnEnter` callbacks.
	/// @param {String} state The name of the state to transition to.
	/// @param {Any} [data] Optional payload data for the transition.
	static PushState = function(_state, _data=undefined)
	{
		// Validate that the target state exists
		if (!struct_exists(__states_str, _state))
		{
			__lpsm_error($"Cannot push to non-existent state: {_state}");
			return self;
		}
		
		// Create snapshot of current state (state reference, age, data)
		var _snapshot = {
			state:				__current,
			state_name: 		__current_name,
			state_age:			__state_age,
			transition_data:	__last_transition_data
		};
		
		// Push snapshot onto the state stack
		array_push(__state_stack, _snapshot);
		
		// Transition to new state WITHOUT executing callbacks
		__previous = __current;
		__current = __states_str[$ _state];
		__current_name = _state;
		__state_age = 0;
		__last_transition_data = _data;
		
		// Add to history
		__AddToHistory(_state);
		
		__lpsm_alert($"Pushed state '{_snapshot.state_name}' and transitioned to '{_state}' (stack depth: {array_length(__state_stack)})");
		
		return self;
	}
	
	/// @desc Pops the top state from the stack and restores it WITHOUT executing `OnLeave` / `OnEnter` callbacks.
	static PopState = function()
	{
		// Check if stack is empty
		if (array_length(__state_stack) == 0)
		{
			__lpsm_error("Cannot pop from empty state stack");
			return self;
		}
		
		// Get snapshot from top of stack
		var _snapshot = array_pop(__state_stack);
		
		// Restore state WITHOUT executing callbacks
		__previous = __current;
		__current = _snapshot[$ "state"];
		__current_name = _snapshot[$ "state_name"];
		__state_age = _snapshot[$ "state_age"];
		__last_transition_data = _snapshot[$ "transition_data"];
		
		// Add to history
		__AddToHistory(__current_name);
		
		__lpsm_alert($"Popped state '{__current_name}' from stack (remaining depth: {array_length(__state_stack)})");
		
		return self;
	}
	
	/// @desc Returns the current depth of the state stack.
	/// @return {Real} Number of states currently on the stack.
	static GetStackDepth = function()
	{
		return array_length(__state_stack);
	}
	
	/// @desc Returns the state snapshot at the top of the stack without removing it.
	/// @return {Struct|Undefined} State snapshot struct with {state, state_name, state_age, transition_data}, or undefined if stack is empty.
	static PeekStack = function()
	{
		return (array_length(__state_stack) == 0) ? undefined : __state_stack[array_length(__state_stack) - 1];
	}
	
	/// @desc Clears all states from the stack.
	static ClearStack = function()
	{
		array_resize(__state_stack, 0);
		__lpsm_alert("State stack cleared");

		return self;
	}
	
	/// @desc Queues a state transition to be processed later. Only one state can be queued at a time (last call wins).
	/// @param {String} state The name of the state to queue.
	/// @param {Any} [data] Optional payload data for the queued transition.
	static QueueState = function(_state, _data=undefined)
	{
		// Validate that the target state exists
		if (!struct_exists(__states_str, _state))
		{
			__lpsm_error($"Cannot queue non-existent state: {_state}");
			return self;
		}
		
		__queued_state = _state;
		__queued_data = _data;
		
		__lpsm_alert($"Queued state '{_state}'");
		
		return self;
	}
	
	/// @desc Processes the queued state transition if one exists. Uses `Change()` internally, respecting all normal transition logic.
	/// @param {Bool} [force=false] Whether to force re-entry if queued state matches current state.
	/// @return {Bool} Returns true if a transition occurred, false if no state was queued.
	static QueueProcess = function(_force=false)
	{
		if (is_undefined(__queued_state) ) return false;
		
		var _state = __queued_state;
		var _data = __queued_data;
		
		// Clear queue before transition
		__queued_state = undefined;
		__queued_data = undefined;
		
		// Execute transition
		Change(_state, _force, _data);
		
		__lpsm_alert($"Processed queued state '{_state}'");
		
		return true;
	}

	/// @desc Checks if a state transition is currently queued.
	/// @return {Bool} Returns true if a state is queued, false otherwise.
	static QueueHas = function()
	{
		return (!is_undefined(__queued_state) );
	}

	/// @desc Returns the name of the queued state without processing it.
	/// @return {String,Undefined} The queued state name, or undefined if no state is queued.
	static QueueGet = function()
	{
		return __queued_state;
	}
	
	/// @desc Clears the queued state without processing it.
	static QueueClear = function()
	{
		if (!is_undefined(__queued_state) )
		{
			var _cleared = __queued_state;
			__queued_state = undefined;
			__queued_data = undefined;

			__lpsm_alert($"Cleared queued state '{_cleared}'");
		}

		return self;
	}

	/// @desc Returns a string for debugging/serialization. 
	/// Example: "LpSMEx(current=idle, previous=walk, age=5, history=12, stack=2, queued=run, states=[idle,walk,run])"
	/// @return {String} 
	static toString = function()
	{
		var _cur = __current.__name ?? string(__current);
		var _prev = __previous.__name ?? string(__previous);
		var _hist_len = array_length(__history_arr);
		var _stack_depth = array_length(__state_stack);
		var _queued = __queued_state ?? "none";
		
		var _len = array_length(__states_arr);
		var _s = "[";
		var _i = 0; repeat(_len) 
		{
			_s += string(__states_arr[_i]);
			if (_i < _len - 1) _s += ", ";
			
			_i++;
		}
		_s += "]";
		
		return $"LpSMEx(current={_cur}, previous={_prev}, age={__state_age}, history={_hist_len}, stack={_stack_depth}, queued={_queued}, states={_s})";
	}

	#endregion
}