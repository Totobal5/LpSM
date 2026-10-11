# LpSM

[![Made with GameMaker Studio 2](https://img.shields.io/badge/Made%20with-GameMaker_Studio_2-000000.svg?style=for-the-badge&logo=data%3Aimage%2Fpng%3Bbase64%2CiVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAMAAAAolt3jAAAAZlBMVEX%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2F%2BrG8stAAAAIXRSTlMABg0OFBkfcn1%2Bf4CBgoOFhoeIiouWmNDa5ebp8PX2%2B%2F6o6Vq%2BAAAAY0lEQVR42k2OWQ6AIAwFn%2BIOioobrnD%2FS4o0EeanmQxNAdErRFTWtsFq6%2BiiZozz0CSnTjYBwo0RkF8DWDLf51Ni9K%2FYdq0Fy3KAfzk97M7goK1F%2F4rGH9Kk1OlboQtEDIrmC%2BU3CVxTr%2FRMAAAAAElFTkSuQmCC)](https://www.yoyogames.com/gamemaker)

A lightweight Finite-State Machine (FSM) library for GameMaker, designed for game state management.

## Features

- **Lightweight Base FSM** (`LpSM`) - Core state machine with simple registration and transitions
- **Extended FSM** (`LpSMEx`) - Enhanced features including state age tracking, payloads, history, and state stacking
- **Callback-Based** - On-enter and on-leave callbacks for each state

## Installation

1. Import the '.yymps' file into your GameMaker project

## Quick Start

### Basic FSM (LpSM)

```gml
// In Create event
fsm = new LpSM(self);
fsm.Add("idle", on_enter_idle, on_leave_idle)
   .Add("walk", on_enter_walk, on_leave_walk)
   .Add("jump", on_enter_jump, on_leave_jump)
   .Start("idle");

// Transition states
fsm.Change("walk");
fsm.Change("jump");
fsm.ChangePrevious();  // Back to walk

// Query state
var current = fsm.GetCurrentName();
var previous = fsm.GetPreviousName();
```

### State Callbacks

```gml
// Create event setup
function on_enter_walk() {
    // 'this' is bound to the instance
    image_index = 0;
    speed = 2;
}

function on_leave_walk() {
    speed = 0;
}

fsm.Add("walk", on_enter_walk, on_leave_walk);
```

### Extended FSM (LpSMEx)

```gml
// In Create event
fsm = new LpSMEx(self);
fsm.Add("idle", on_enter_idle, on_leave_idle)
   .Add("attack", on_enter_attack, on_leave_attack)
   .Start("idle");

// In Step event
fsm.UpdateStateAge();

if input_attack && fsm.GetStateAge() > 10 {
    fsm.Change("attack", false, {damage: 25});  // With payload
}

// Query state age
var _age = fsm.GetStateAge();
show_debug_message($"Been in {fsm.GetCurrentName()} for {_age} frames");

// Check history
if fsm.WasInState("attack") {
    show_debug_message("Has attacked before");
}

// Push temporary state (pause menu)
fsm.PushState("paused");  // No callbacks triggered
// Later...
fsm.PopState();  // Back to previous state
```

### State Payloads & Transitions

```gml
// Pass data with state transition
fsm.Change("level-complete", false, {score: 1000, time: 42.5});

// Retrieve transition data
var data = fsm.GetLastTransitionData();
var score = data.score;

// Queued transitions (LpSMEx)
fsm.QueueState("next-level", {level_num: 2});
// Later in Step event:
fsm.QueueProcess();
```

## API Reference

### LpSM (Base)

| Method | Description |
|--------|-------------|
| `Add(name, on_enter, on_leave)` | Register a state with callbacks |
| `Start(state)` | Initialize FSM and enter initial state |
| `Change(state, force=false)` | Transition to a new state |
| `ChangePrevious()` | Return to previous state |
| `GetCurrent()` | Get current state struct |
| `GetCurrentName()` | Get current state name |
| `GetPrevious()` | Get previous state struct |
| `GetPreviousName()` | Get previous state name |
| `SetDefault(on_enter, on_leave)` | Set default callbacks for states |
| `toString()` | Debug string representation |

### LpSMEx (Extended)

Inherits all LpSM methods plus:

| Method | Description |
|--------|-------------|
| `UpdateStateAge()` | Increment state age (call in Step event) |
| `GetStateAge()` | Get current state duration in frames |
| `SetStateAge(age)` | Manually set state age |
| `GetLastTransitionData()` | Get payload from last transition |
| `SetLastTransitionData(data)` | Manually set transition data |
| `WasInState(state_name)` | Check if state was visited |
| `GetPreviousState(steps_back=1)` | Get historical state name |
| `GetStateHistory()` | Get complete history array |
| `ClearHistory()` | Clear state history |
| `SetHistoryLimit(limit)` | Configure history size |
| `PushState(state, data=undefined)` | Push overlay state (no callbacks) |
| `PopState()` | Restore previous state from stack |
| `QueueState(state, data=undefined)` | Buffer a transition |
| `QueueProcess(force=false)` | Execute queued transition |
| `QueueHas()` | Check whether there is a queued transition |
| `QueueGet()` | Get queued state name without processing |
| `QueueClear()` | Clear queued transition |

## Configuration

Edit `scripts/LpSM_Config/LpSM_Config.gml` to customize:

```gml
#macro __LPSM_DEBUG_ALERT   false    // Enable trace messages
#macro __LPSM_DEBUG_ERROR   false    // Enable error messages
#macro __LPSM_DEFAULT_STATE "Not-Started"  // Initial state name
#macro __LPSM_HISTORY_LENGTH 50      // Use infinity for unlimited history
```

## Convention Guide

### State Names
Use **kebab-case** for consistency:
```gml
fsm.Add("standing-idle", ...)
fsm.Add("walking-left", ...)
fsm.Add("jumping-air", ...)
```

### Callback Signatures
```gml
// OnEnter: new state is entered
on_enter_state = function(current_state, previous_state) {
    // Setup for new state
}

// OnLeave: current state is exited
on_leave_state = function(current_state, target_state) {
    // Cleanup from current state
}
```

### Target Context
Always pass a valid target to FSM constructor:
```gml
fsm = new LpSM(self);      // For instances
fsm = new LpSM(other);     // For structs/other objects
```

## Examples

### Player Character States
```gml
fsm.Add("idle", player_idle, player_idle_end)
   .Add("running", player_running, player_running_end)
   .Add("jumping", player_jumping, player_jumping_end)
   .Add("falling", player_falling, player_falling_end)
   .Add("dashing", player_dashing, player_dashing_end)
   .Start("idle");
```

### UI Menu States
```gml
var menu_fsm = new LpSMEx(menu_struct);
menu_fsm.Add("main", menu_show_main, menu_hide_main)
        .Add("options", menu_show_options, menu_hide_options)
        .Add("paused", menu_show_paused, menu_hide_paused)
        .Start("main");
```

### Enemy AI States
```gml
ai_fsm = new LpSMEx(self);
ai_fsm.Add("patrol", ai_patrol_enter, ai_patrol_exit)
      .Add("chase", ai_chase_enter, ai_chase_exit)
      .Add("attack", ai_attack_enter, ai_attack_exit)
      .Add("stunned", ai_stunned_enter, ai_stunned_exit)
      .Start("patrol");

// In Step event
ai_fsm.UpdateStateAge();
if ai_fsm.GetStateAge() > 60 && enemy_sees_player {
    ai_fsm.Change("chase");
}
```

## Best Practices

1. **One FSM per responsibility** - Don't reuse FSMs across unrelated concerns
2. **Keep callbacks focused** - Callbacks should handle setup/cleanup, not game logic
3. **Call UpdateStateAge() every frame** - Required for LpSMEx state tracking
4. **Use force reentry sparingly** - Only when you need to restart state setup
5. **Check history bounds** - `GetPreviousState()` returns `undefined` if not enough steps back
6. **Avoid circular transitions** - Use `ChangePrevious()` or queued transitions instead

## Performance

- Minimal memory footprint - only stores state names and callbacks
- O(1) state lookup via internal struct map
- No automatic updates - manually call `UpdateStateAge()` for precise control
- History limited to 50 states by default (configurable, supports `infinity`)

## License

MIT License - See [LICENCE](LICENCE) file for details

## Contributing

Contributions welcome! Please maintain the coding style. Fork the repo, make changes, and submit a pull request with a clear description of your changes.