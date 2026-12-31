extends RefCounted
## Host applies pose weights to existing rig, and owns props and movement lock.
signal pose(weights: Dictionary)
signal completed(action: String)
signal cancelled(action: String)
const CLIPS = {
 "tea_prepare": [[0.0,0.0,0.0],[0.3,0.7,0.2],[0.7,0.8,0.8],[1.0,0.0,0.0]],
 "serve": [[0.0,0.0,0.0],[0.4,0.8,0.6],[0.8,0.8,0.6],[1.0,0.0,0.0]],
 "eat": [[0.0,0.0,0.0],[0.4,0.9,0.1],[0.7,0.9,0.1],[1.0,0.0,0.0]],
 "drink": [[0.0,0.0,0.0],[0.4,0.8,0.1],[0.8,0.8,0.1],[1.0,0.0,0.0]],
 "board": [[0.0,0.0,0.0],[0.5,0.5,0.7],[1.0,0.0,0.0]],
 "exit": [[0.0,0.0,0.0],[0.5,0.6,0.5],[1.0,0.0,0.0]],
 "phone": [[0.0,0.0,0.0],[0.3,0.7,0.1],[0.8,0.7,0.1],[1.0,0.0,0.0]],
 "lift": [[0.0,0.0,0.0],[0.5,0.7,0.1],[1.0,0.0,0.0]],
 "greet": [[0.0,0.0,0.0],[0.5,0.8,0.0],[1.0,0.0,0.0]]}
var weights:=Vector2.ZERO
var action := ""
var elapsed := 0.0
var duration := 1.0
func begin(key: String, seconds: float) -> bool:
 if not action.is_empty() or not CLIPS.has(key): return false
 action = key
 elapsed = 0.0
 duration = clampf(seconds, 0.3, 30.0)
 return true
func tick(delta: float) -> void:
 if action.is_empty(): return
 elapsed += delta
 var t := clampf(elapsed / duration, 0.0, 1.0)
 var frames: Array = CLIPS[action]
 for i in range(1, frames.size()):
  var a: Array = frames[i-1]
  var b: Array = frames[i]
  if t <= float(b[0]):
   var u := smoothstep(0.0, 1.0, (t-float(a[0]))/(float(b[0])-float(a[0])))
   weights=Vector2(lerpf(a[1],b[1],u),lerpf(a[2],b[2],u))
   pose.emit({"right":weights.x,"left":weights.y})
   break
 if t >= 1.0:
  var key := action
  action = ""
  weights=Vector2.ZERO
  completed.emit(key)
func cancel() -> void:
 if action.is_empty(): return
 var key := action
 action = ""
 weights=Vector2.ZERO
 pose.emit({"right":0.0,"left":0.0})
 cancelled.emit(key)
