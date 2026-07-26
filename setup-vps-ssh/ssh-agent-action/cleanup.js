const { execFileSync } = require("node:child_process");
const path = require("node:path");

try {
  execFileSync("bash", [path.join(__dirname, "..", "cleanup.sh")], {
    stdio: "inherit",
    env: process.env,
  });
} catch (error) {
  console.log(error.message);
  console.log("Cleanup failed, proceeding anyway");
}
