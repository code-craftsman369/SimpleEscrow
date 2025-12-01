const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SimpleEscrow", function () {
  let escrow;
  let buyer, seller, arbiter;

  beforeEach(async function () {
    [buyer, seller, arbiter] = await ethers.getSigners();
    
    const SimpleEscrow = await ethers.getContractFactory("SimpleEscrow");
    escrow = await SimpleEscrow.deploy();
  });

  it("Should create a transaction", async function () {
    const amount = ethers.parseEther("1.0");
    
    const tx = await escrow.connect(buyer).createTransaction(
      seller.address,
      arbiter.address,
      { value: amount }
    );
    
    await tx.wait();
    
    const txData = await escrow.getTransaction(0);
    expect(txData.buyer).to.equal(buyer.address);
    expect(txData.seller).to.equal(seller.address);
    expect(txData.amount).to.equal(amount);
  });

  it("Should complete transaction", async function () {
    const amount = ethers.parseEther("1.0");
    
    await escrow.connect(buyer).createTransaction(
      seller.address,
      arbiter.address,
      { value: amount }
    );
    
    const initialBalance = await ethers.provider.getBalance(seller.address);
    
    await escrow.connect(buyer).completeTransaction(0);
    
    const finalBalance = await ethers.provider.getBalance(seller.address);
    expect(finalBalance).to.be.gt(initialBalance);
  });

  it("Should refund transaction", async function () {
    const amount = ethers.parseEther("1.0");
    
    await escrow.connect(buyer).createTransaction(
      seller.address,
      arbiter.address,
      { value: amount }
    );
    
    const initialBalance = await ethers.provider.getBalance(buyer.address);
    
    await escrow.connect(arbiter).refundTransaction(0);
    
    const finalBalance = await ethers.provider.getBalance(buyer.address);
    expect(finalBalance).to.be.gt(initialBalance);
  });
});