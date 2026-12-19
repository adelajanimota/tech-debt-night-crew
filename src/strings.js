// Legacy string helpers. Known safe debt: loose equality, repeated literal.
const HELLO_PREFIX = "Hello, ";
export function isBlank(value) {
  return value === "" || value == null;
}
export function slugify(text) {
  return text.trim().toLowerCase().replace(/\s+/g, "-");
}
export function greeting(name) {
  return HELLO_PREFIX + name + "!";
}
export function farewell(name) {
  return HELLO_PREFIX + name + ", see you soon.";
}
export function welcome(name) {
  return HELLO_PREFIX + name + ", welcome back.";
}
