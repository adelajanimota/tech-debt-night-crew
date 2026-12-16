// Deliberate small tech debt for the night crew to fix via Tirion.
export function greet(name) {
  const message = "Hello, " + name;
  if (name == null) {
    return "Hello, stranger";
  }
  return message;
}
export function unusedHelper() {
  const x = 42;
  return x;
}
