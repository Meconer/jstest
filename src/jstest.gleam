import gleam/float
import gleam/list
import paint as p
import paint/canvas

pub type Ball {
  Ball(x: Float, y: Float, velocity: Float)
}

pub type World {
  World(balls: List(Ball), last_timestamp: Float)
}

fn update_ball(ball: Ball, dt: Float, should_jump: Bool) -> Ball {
  let gravity = 800.0
  let floor = 400.0

  // 1. Check for jump
  let v_start = case should_jump {
    True -> -400.0 -. { random_float() *. 200.0 }
    // Add some random "pop"
    False -> ball.velocity
  }

  // 2. Physics
  let new_v = v_start +. { gravity *. dt }
  let new_y = ball.y +. { new_v *. dt }

  // 3. Bounce
  let #(final_y, final_v) = case new_y >=. floor {
    True -> #(floor, new_v *. -0.7)
    False -> #(new_y, new_v)
  }

  Ball(x: ball.x, y: final_y, velocity: final_v)
}

// This is our top-level recursive loop
@target(javascript)
fn run_loop(state: World, current_timestamp: Float) {
  let delta_time = case state.last_timestamp == 0.0 {
    True -> 0.0
    False -> { current_timestamp -. state.last_timestamp } /. 1000.0
  }

  // Cap delta_time to avoid "teleporting" if you switch tabs
  let dt = float.min(delta_time, 0.1)

  let jumping = check_jump()

  let updated_balls =
    state.balls
    |> list.map(fn(ball) { update_ball(ball, dt, jumping) })

  // Render every ball
  let shapes =
    list.map(updated_balls, fn(ball) {
      p.circle(20.0)
      |> p.fill(p.colour_rgb(0, 100, 255))
      |> p.translate_xy(ball.x, ball.y)
    })

  canvas.display(fn(_config) { p.combine(shapes) }, "#my-canvas-id")

  let next_state =
    World(balls: updated_balls, last_timestamp: current_timestamp)
  request_animation_frame(fn(ts) { run_loop(next_state, ts) })
}

@target(javascript)
pub fn main() {
  let initial_balls = [
    Ball(100.0, 50.0, 0.0),
    Ball(200.0, 50.0, 0.0),
    Ball(300.0, 50.0, 0.0),
    Ball(400.0, 50.0, 0.0),
  ]

  let initial_world = World(balls: initial_balls, last_timestamp: 0.0)
  request_animation_frame(fn(ts) { run_loop(initial_world, ts) })
}

// External JavaScript call to the browser's animation engine
@external(javascript, "./ffi.mjs", "raf")
fn request_animation_frame(callback: fn(Float) -> Nil) -> Nil

@external(javascript, "./ffi.mjs", "check_jump")
fn check_jump() -> Bool

@external(javascript, "./ffi.mjs", "random_float")
fn random_float() -> Float
