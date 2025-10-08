import { describe, expect, it } from "vitest";

const accounts = simnet.getAccounts();
const deployer = accounts.get("deployer")!;
const user1 = accounts.get("wallet_1")!;
const user2 = accounts.get("wallet_2")!;

describe("EV Charging Network Contract", () => {
  it("registers a new charging station successfully", () => {
    const { result } = simnet.callPublicFn("ev-charging", "register-station", 
      [Cl.stringAscii("123 Main St"), Cl.uint(100)], deployer);
    expect(result).toBeOk(Cl.uint(1));
  });

  it("retrieves station information correctly", () => {
    simnet.callPublicFn("ev-charging", "register-station", 
      [Cl.stringAscii("456 Oak Ave"), Cl.uint(150)], user1);
    const station = simnet.callReadOnly("ev-charging", "get-station", [Cl.uint(1)], user1);
    expect(station.result).toBeSome();
  });

  it("prevents registration with zero rate", () => {
    const { result } = simnet.callPublicFn("ev-charging", "register-station", 
      [Cl.stringAscii("789 Elm St"), Cl.uint(0)], user1);
    expect(result).toBeErr(Cl.uint(104));
  });

  it("starts a charging session at active station", () => {
    simnet.callPublicFn("ev-charging", "register-station", 
      [Cl.stringAscii("Station A"), Cl.uint(200)], deployer);
    const { result } = simnet.callPublicFn("ev-charging", "start-session", 
      [Cl.uint(1)], user1);
    expect(result).toBeOk(Cl.uint(1));
  });

  it("completes session with correct payment", () => {
    simnet.callPublicFn("ev-charging", "register-station", 
      [Cl.stringAscii("Station B"), Cl.uint(100)], deployer);
    simnet.callPublicFn("ev-charging", "start-session", [Cl.uint(1)], user2);
    const { result } = simnet.callPublicFn("ev-charging", "end-session", 
      [Cl.uint(1), Cl.uint(50)], user2);
    expect(result).toBeOk(Cl.uint(5000));
  });

  it("prevents unauthorized rate updates", () => {
    simnet.callPublicFn("ev-charging", "register-station", 
      [Cl.stringAscii("Station C"), Cl.uint(120)], deployer);
    const { result } = simnet.callPublicFn("ev-charging", "update-station-rate", 
      [Cl.uint(1), Cl.uint(200)], user1);
    expect(result).toBeErr(Cl.uint(102));
  });

  it("allows owner to update station rate", () => {
    simnet.callPublicFn("ev-charging", "register-station", 
      [Cl.stringAscii("Station D"), Cl.uint(130)], user1);
    const { result } = simnet.callPublicFn("ev-charging", "update-station-rate", 
      [Cl.uint(1), Cl.uint(180)], user1);
    expect(result).toBeOk(Cl.bool(true));
  });
});