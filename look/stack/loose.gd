extends RigidBody3D
## A loose thing: the rigid body a stack follows. Made by Stack.body(kind), on layer 4 ("loose things").
## The body tilts, tips, rolls and comes to rest; the stack is its child named "look" and goes with it whole.

## It struck something, at this change of speed in metres a second: the moment for the clatter that turns the
## dogs' heads, for the dust, and for the hurt a falling pot does.
signal struck(speed: float)

var _was := Vector3.ZERO


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if state.get_contact_count() > 0:
		var hit := (_was - state.linear_velocity).length()
		if hit > 1.0:
			struck.emit(hit)
		# Rolling resistance, only while it touches something, so a thing in the air keeps its tumble. It grows as
		# the thing slows: found by the self-test, a round thing with none rolls on for more than 3 seconds.
		var slow := state.linear_velocity.length() < 0.6 and state.angular_velocity.length() < 3.0
		state.angular_velocity *= exp(-state.step * (9.0 if slow else 1.5))
		if slow:
			state.linear_velocity *= exp(-state.step * 3.0)
	_was = state.linear_velocity
