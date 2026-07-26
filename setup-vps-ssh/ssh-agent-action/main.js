const { execFileSync } = require("node:child_process");
const path = require("node:path");

execFileSync("bash", [path.join(__dirname, "..", "ssh-agent.sh")], {
  stdio: "inherit",
  env: process.env,
});
