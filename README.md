# Time-Locked Personal Vault (Foundry)

A personal savings vault smart contract where ETH is locked until a specific unlock timestamp. Deposits are accepted from the owner, and withdrawals are only possible after the unlock time.

## Features

- Time-locked ETH vault
- Owner-only deposits, withdrawals, and lock extensions
- Lock time can only be extended, never shortened
- Custom errors for gas efficiency
- Events for all state changes

## Contract

- Source: `src/PersonalVault.sol`
- Storage `owner`: vault owner
- Storage `unlockTime`: timestamp when withdrawals are allowed
- Event `Deposit(address sender, uint256 amount)`
- Event `Withdrawal(uint256 amount, uint256 timestamp)`
- Event `LockExtended(uint256 newUnlockTime)`
- Error `FundsLocked()`
- Error `NotOwner()`
- Error `InvalidUnlockTime()`
- Error `NoBalance()`

## Local Development

### Build

```shell
forge build
```

### Test

```shell
forge test
```

Note: `foundry.toml` sets `offline = true` to avoid a Foundry crash in some environments.
For deployment, override with `FOUNDRY_OFFLINE=false` or remove that setting.

## Deploy (Sepolia)

Use the provided script:

```shell
export SEPOLIA_RPC_URL="https://sepolia.infura.io/v3/..."
export PRIVATE_KEY="0xYOUR_PRIVATE_KEY"
export UNLOCK_TIME=$(($(date +%s)+300)) # 5 minutes from now

FOUNDRY_OFFLINE=false forge script script/DeployPersonalVault.s.sol:DeployPersonalVault \
  --rpc-url "$SEPOLIA_RPC_URL" \
  --broadcast
```
- Hash: 0xe8961b6bb73d323facfdb50aeadafdde22e2ca06d4e2ddcb2b507a66a0cc4a01
- Contract Address: 0x2988b9B7c6CDE37C1C37aA0f69D0F09443504327

## Verify (Sepolia)

```shell
export ETHERSCAN_API_KEY="your_key"

FOUNDRY_OFFLINE=false forge verify-contract \
  --chain sepolia \
  --etherscan-api-key "$ETHERSCAN_API_KEY" \
  <DEPLOYED_CONTRACT_ADDRESS> \
  src/PersonalVault.sol:PersonalVault \
  --constructor-args $(cast abi-encode "constructor(uint256)" "$UNLOCK_TIME")
```

## Usage Checklist

- Deploy with `unlockTime` in the future
- Deposit ETH as the owner
- Attempt early withdrawal and expect `FundsLocked()`
- Extend lock time with a later timestamp
- Withdraw after unlock time
