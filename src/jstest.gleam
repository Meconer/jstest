import gleam/float
import gleam/io
import paint as p
import paint/canvas

pub type Ball {
  Ball(y: Float, velocity: Float, last_timestamp: Float)
}

// This is our top-level recursive loop
@target(javascript)
fn run_loop(state: Ball, current_timestamp: Float) {
  let delta_time = case state.last_timestamp == 0.0 {
    True -> 0.0
    False -> { current_timestamp -. state.last_timestamp } /. 1000.0
  }

  // Cap delta_time to avoid "teleporting" if you switch tabs
  let dt = float.min(delta_time, 0.1)

  // 1. Check for Input
  let velocity_at_start_of_frame = case check_jump() {
    True -> -500.0
    // Strong upward blast!
    False -> state.velocity
  }

  // 2. Apply gravity
  let gravity = 1000.0
  let new_velocity = velocity_at_start_of_frame +. gravity *. dt
  let new_y = state.y +. new_velocity *. dt

  // 3. Collision
  let floor = 400.0
  let #(final_y, final_velocity) = case new_y >=. floor {
    True -> #(floor, new_velocity *. -0.95)
    // Bounce with 95% energy
    False -> #(new_y, new_velocity)
  }

  // 4. Render
  canvas.display(
    fn(_config) {
      p.circle(15.0)
      |> p.fill(p.colour_rgb(255, 0, 100))
      |> p.translate_xy(250.0, final_y)
    },
    "#my-canvas-id",
  )

  let next_state =
    Ball(
      y: final_y,
      velocity: final_velocity,
      last_timestamp: current_timestamp,
    )
  request_animation_frame(fn(ts) { run_loop(next_state, ts) })
}

@target(javascript)
pub fn main() {
  let initial_ball = Ball(y: 50.0, velocity: 0.0, last_timestamp: 0.0)
  run_loop(initial_ball, 0.0)
}

// External JavaScript call to the browser's animation engine
@external(javascript, "./ffi.mjs", "raf")
fn request_animation_frame(callback: fn(Float) -> Nil) -> Nil

@external(javascript, "./ffi.mjs", "check_jump")
fn check_jump() -> Bool
