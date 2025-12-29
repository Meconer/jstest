export function raf(callback) {
  // We explicitly call the function and pass the timestamp
  requestAnimationFrame((ts) => callback(ts));
}

let needsJump = false;

// Listen for clicks
window.addEventListener("mousedown", () => {
  needsJump = true;
});

export function check_jump() {
  if (needsJump) {
    needsJump = false;
    return true;
  }
  return false;
};

export const random_float = Math.random