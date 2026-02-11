/// @desc Extended finite-state machine constructor that inherits from LpSM and adds advanced features:
/// - State Age: Track how long you've been in the current state
/// - Payloads: Pass data with state transitions  
/// - History: Track previously visited states
/// - State Stack: Push/Pop states for temporary overlay states (e.g., pause menus)
/// - Queued Transitions: Buffer a state change to process later
/// .
/// `var fsm = new LpSMEx(self)`
///     `.Add("idle", on_enter_idle, on_leave_idle)`
///     `.Add("walk", on_enter_walk, on_leave_walk)`
///     `.Start("idle");`
/// @param {Struct,Instance} [target=other] The context (target) to bind state callbacks to. Used via `method(target, handler)`.
function LpSMEx(_target=other) : LpSM(_target) constructor 
{
	/// @ignore
	state_age = 0;
	/// @ignore
	last_transition_data = undefined;
	/// @ignore
	history_arr = [];
	/// @ignore
	history_limit = __LPSM_HISTORY_LENGTH;
	/// @ignore
	state_stack = [];
	/// @ignore
	queued_state = undefined;
	/// @ignore
	queued_data = undefined;
	
	/// @desc Attempts to transition the state machine to the given state. The state parameter may be either a state name or number. 
    /// On success, previous/current are updated, state_age is reset, and the state's on_enter handler is invoked.
	/// @param {String,Real} state - State name or index to start.
	/// @param {Any} [data] Optional payload data to pass with the transition.
    /// @return {Struct.LpsmEx} Returns `self`.
	static Start = function(_state, _data = undefined)
	{
		// A number was passed (index lookup)
		var _key = _state;
		if (!is_string(_state) ) _key = states_arr[_state];
		
		// Validate that the state exists
		if (!struct_exists(states_str, _key) ) 
        {
			__lpsm_error($"Start() - state '{_state}' not found");
			return self;
		}
		
		var _current = states_str[$ _key];
		previous = current;
		current = _current;
		current_name = _current.name;
		state_age = 0;
		last_transition_data = _data;
		__AddToHistory(_current.name);
		
		current.OnEnter(_current, __default_state);
        
		return self;
	}
	
	/// @param {string,real} state
	/// @param {bool} [force] If true, will re-enter same state (re-execute on_leave & on_enter)
	/// @param {Any} [data] Optional payload data to pass with the transition.
    /// @return {Struct.LpsmEx} Returns `self`.
	static Change = function(_state, _force=false, _data=undefined) 
	{
		var _key = _state;
		if (!is_string(_state) ) _key = states_arr[_state];
		
		// Validar existencia del estado
		if (!struct_exists(states_str, _key) )
        {
			__lpsm_error($"Change() - target state '{_state}' not found");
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
		state_age =     0;
		last_transition_data = _data;
		__AddToHistory(_to.name);
		
		// Execute on_enter callback on the new state
		current.OnEnter(_to, _current);
		
		// Log change
		__lpsm_trace($"Change {_current.name} to {_to.name}");
		
		return self;
	}
	
	/// @desc Increments the current state's age by 1. Call this in your Step event to track state duration.
	/// @return {Struct.LpsmEx} Returns `self`.
	static UpdateStateAge = function()
	{
		state_age += 1;
		return self;
	}
	
	/// @desc Returns the current state's age in frames.
	/// @return {Real} Current state age.
	static GetStateAge = function()
	{
		return state_age;
	}
	
	/// @desc Sets the current state's age to a specific value.
	/// @param {Real} age The new state age value.
	/// @return {Struct.LpsmEx} Returns `self`.
	static SetStateAge = function(_age)
	{
		state_age = _age;
		return self;
	}
	
	/// @desc Returns the last transition's payload data (if any).
	/// @return {Any} Last transition data, undefined if none was set.
	static GetLastTransitionData = function()
	{
		return last_transition_data;
	}
	
	/// @desc Sets the last transition data to a specific value.
	/// @param {Any} data The new transition data.
	/// @return {Struct.LpsmEx} Returns `self`.
	static SetLastTransitionData = function(_data)
	{
		last_transition_data = _data;
		return self;
	}
	
	/// @ignore
	/// @desc Internal: adds the state to history array, respecting the limit.
	static __AddToHistory = function(_state_name)
	{
		array_push(history_arr, _state_name);
		if (array_length(history_arr) > history_limit)
		{
			array_delete(history_arr, 0, 1);
		}
		
		return self;
	}
	
	/// @desc Checks if a state was previously visited.
	/// @param {String} state_name The state name to check.
	/// @return {Bool} True if the state was visited, false otherwise.
	static WasInState = function(_state_name)
	{
		return array_contains(history_arr, _state_name);
	}
	
	/// @desc Returns a previously visited state from history.
	/// @param {Real} [steps_back=1] How many steps back (1 = most recent, 2 = second recent, etc).
	/// @return {String} State name or undefined if not found.
	static GetPreviousState = function(_steps_back = 1)
	{
		var _len = array_length(history_arr);
		var _index = _len - 1 - _steps_back;
		
		if (_index >= 0 && _index < _len)
		{
			return history_arr[_index];
		}

		return undefined;
	}
	
	/// @desc Returns the complete state history array.
	/// @return {Array} Array of visited state names in chronological order.
	static GetStateHistory = function()
	{
		var _copy = [];
		array_copy(_copy, 0, history_arr, 0, array_length(history_arr));
		return _copy;
	}
	
	/// @desc Clears the state history.
	/// @return {Struct.LpsmEx} Returns `self`.
	static ClearHistory = function()
	{
		array_resize(history_arr, 0);
		return self;
	}
	
	/// @desc Sets the maximum number of states to keep in history.
	/// @param {Real} limit The new history size limit.
	/// @return {Struct.LpsmEx} Returns `self`.
	static SetHistoryLimit = function(_limit)
	{
		history_limit = max(1, _limit);
		
		// Trim history if it exceeds the new limit
		if (array_length(history_arr) > history_limit)
		{
			var _excess = array_length(history_arr) - history_limit;
			array_delete(history_arr, 0, _excess);
		}

		return self;
	}
	
	/// @desc Pushes the current state onto the stack and transitions to a new state WITHOUT executing OnLeave/OnEnter callbacks.
	/// @param {String} _state The name of the state to transition to.
	/// @param {Any} [_data] Optional payload data for the transition.
	/// @return {Struct.LpsmEx} Returns `self`.
	static PushState = function(_state, _data=undefined)
	{
		// Validate that the target state exists
		if (!struct_exists(states_str, _state))
		{
			__lpsm_error($"Cannot push to non-existent state: {_state}");
			return self;
		}
		
		// Create snapshot of current state (state reference, age, data)
		var _snapshot = {
			state: current,
			state_name: current_name,
			state_age: state_age,
			transition_data: last_transition_data
		};
		
		// Push snapshot onto stack
		array_push(state_stack, _snapshot);
		
		// Transition to new state WITHOUT executing callbacks
		previous = current;
		current = states_str[$ _state];
		current_name = _state;
		state_age = 0;
		last_transition_data = _data;
		
		// Add to history
		__AddToHistory(_state);
		
		__lpsm_trace($"Pushed state '{_snapshot.state_name}' and transitioned to '{_state}' (stack depth: {array_length(state_stack)})");
		
		return self;
	}
	
	/// @desc Pops the top state from the stack and restores it WITHOUT executing OnLeave/OnEnter callbacks.
	/// @return {Struct.LpsmEx} Returns `self`, or `self` if stack is empty.
	static PopState = function()
	{
		// Check if stack is empty
		if (array_length(state_stack) == 0)
		{
			__lpsm_error("Cannot pop from empty state stack");
			return self;
		}
		
		// Get snapshot from top of stack
		var _snapshot = array_pop(state_stack);
		
		// Restore state WITHOUT executing callbacks
		previous = current;
		current = _snapshot[$ "state"];
		current_name = _snapshot[$ "state_name"];
		state_age = _snapshot[$ "state_age"];
		last_transition_data = _snapshot[$ "transition_data"];
		
		// Add to history
		__AddToHistory(current_name);
		
		__lpsm_trace($"Popped state '{current_name}' from stack (remaining depth: {array_length(state_stack)})");
		
		return self;
	}
	
	/// @desc Returns the current depth of the state stack.
	/// @return {Real} Number of states currently on the stack.
	static GetStackDepth = function()
	{
		return array_length(state_stack);
	}
	
	/// @desc Returns the state snapshot at the top of the stack without removing it.
	/// @return {Struct|Undefined} State snapshot struct with {state, state_name, state_age, transition_data}, or undefined if stack is empty.
	static PeekStack = function()
	{
		if (array_length(state_stack) == 0)
		{
			return undefined;
		}
		
		return state_stack[array_length(state_stack) - 1];
	}
	
	/// @desc Clears all states from the stack.
	/// @return {Struct.LpsmEx} Returns `self`.
	static ClearStack = function()
	{
		array_resize(state_stack, 0);
		__lpsm_trace("State stack cleared");
		return self;
	}
	
	/// @desc Queues a state transition to be processed later. Only one state can be queued at a time (last call wins).
	/// @param {String} _state The name of the state to queue.
	/// @param {Any} [_data] Optional payload data for the queued transition.
	/// @return {Struct.LpsmEx} Returns `self`.
	static QueueState = function(_state, _data=undefined)
	{
		// Validate that the target state exists
		if (!struct_exists(states_str, _state))
		{
			__lpsm_error($"Cannot queue non-existent state: {_state}");
			return self;
		}
		
		queued_state = _state;
		queued_data = _data;
		
		__lpsm_trace($"Queued state '{_state}'");
		
		return self;
	}
	
	/// @desc Processes the queued state transition if one exists. Uses Change() internally, respecting all normal transition logic.
	/// @param {Bool} [_force=false] Whether to force re-entry if queued state matches current state.
	/// @return {Bool} Returns true if a transition occurred, false if no state was queued.
	static ProcessQueuedState = function(_force=false)
	{
		if (queued_state == undefined)
		{
			return false;
		}
		
		var _state = queued_state;
		var _data = queued_data;
		
		// Clear queue before transition
		queued_state = undefined;
		queued_data = undefined;
		
		// Execute transition
		Change(_state, _force, _data);
		
		__lpsm_trace($"Processed queued state '{_state}'");
		
		return true;
	}
	
	/// @desc Checks if a state transition is currently queued.
	/// @return {Bool} Returns true if a state is queued, false otherwise.
	static HasQueuedState = function()
	{
		return (queued_state != undefined);
	}
	
	/// @desc Returns the name of the queued state without processing it.
	/// @return {String|Undefined} The queued state name, or undefined if no state is queued.
	static GetQueuedState = function()
	{
		return queued_state;
	}
	
	/// @desc Clears the queued state without processing it.
	/// @return {Struct.LpsmEx} Returns `self`.
	static ClearQueuedState = function()
	{
		if (queued_state != undefined)
		{
			__lpsm_trace($"Cleared queued state '{queued_state}'");
			queued_state = undefined;
			queued_data = undefined;
		}
		return self;
	}

    /// @desc Returns a concise string representation for debugging/serialization. 
    /// Example: "LpSMEx(current=idle, previous=walk, age=5, history=12, stack=2, queued=run, states=[idle,walk,run])"
    /// @return {String} 
    static toString = function()
    {
        var _cur = current.name ?? string(current);
        var _prev = previous.name ?? string(previous);
        var _hist_len = array_length(history_arr);
        var _stack_depth = array_length(state_stack);
        var _queued = queued_state ?? "none";
        
        var _len = array_length(states_arr);
        var _s = "[";
        var _i = 0; repeat(_len) 
        {
            _s += string(states_arr[_i]);
            if (_i < _len - 1) _s += ", ";
            
            _i++;
        }
        _s += "]";
        
        return $"LpSMEx(current={_cur}, previous={_prev}, age={state_age}, history={_hist_len}, stack={_stack_depth}, queued={_queued}, states={_s})";
    }
}