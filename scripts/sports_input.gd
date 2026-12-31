extends RefCounted
# Abstract sports controls; scene adapters must apply actual physics.
static func football_pass(origin: Vector3, target: Vector3, power: float) -> Vector3:
 return (target-origin).normalized()*clampf(power,0.0,1.0)*18.0
static func cricket_contact(timing_error: float, power: float, direction: Vector3) -> Vector3:
 var quality: float = clampf(1.0-absf(timing_error)/0.35,0.0,1.0)
 return direction.normalized()*quality*clampf(power,0.0,1.0)*24.0
static func keeper_target(ball: Vector3, goal: Vector3, half_width: float) -> Vector3:
 return Vector3(clampf(ball.x,goal.x-half_width,goal.x+half_width),goal.y,goal.z)
