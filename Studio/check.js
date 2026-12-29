// Exact per-game launcher contract. No installed game is needed.
const assert = require("node:assert/strict");
const game = process.env.UC_FIXTURE
  ? JSON.parse(Buffer.from(process.env.UC_FIXTURE,"base64"))
  : require("./game.json");

assert.equal(game.key, "cave");
assert.equal(game.bundle, "com.retroshoppt.donpachi");
assert.equal(game.app, "DonPachi.app");
assert.equal(game.support, "DonPachi");
assert.equal(new Set(game.profiles.map(p => p.label)).size, 3);
assert.deepEqual(game.profiles.map(p => p.args), [
  [],
  [
    "--arcade-timing"
  ],
  [
    "--scale",
    "2"
  ]
]);
console.log("PASS",process.platform,process.arch,game.key,"one bundle, three profiles");
