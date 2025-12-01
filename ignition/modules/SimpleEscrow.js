const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");

module.exports = buildModule("SimpleEscrowModule", (m) => {
  const escrow = m.contract("SimpleEscrow");

  return { escrow };
});