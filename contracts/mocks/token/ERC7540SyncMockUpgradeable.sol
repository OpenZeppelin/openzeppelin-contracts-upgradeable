// SPDX-License-Identifier: MIT

pragma solidity ^0.8.31;

import {ERC7540Upgradeable} from "../../token/ERC20/extensions/ERC7540Upgradeable.sol";
// Aliased because `ERC7540SyncDeposit` is shadowed by the custom error of the same name inside ERC7540.
import {ERC7540SyncDepositUpgradeable as SyncDeposit} from "../../token/ERC20/extensions/ERC7540SyncDepositUpgradeable.sol";
import {ERC7540SyncRedeemUpgradeable} from "../../token/ERC20/extensions/ERC7540SyncRedeemUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";

abstract contract ERC7540SyncMockUpgradeable is Initializable, SyncDeposit, ERC7540SyncRedeemUpgradeable {
    function __ERC7540SyncMock_init() internal onlyInitializing {
    }

    function __ERC7540SyncMock_init_unchained() internal onlyInitializing {
    }
    // Always `false` during construction (calldata is empty), but not a compile-time constant. Otherwise the
    // optimizer sees that the constructor always reverts, drops the immutable assignments, and compilation fails.
    function _isDepositAsync() internal pure override(ERC7540Upgradeable, SyncDeposit) returns (bool) {
        return msg.data.length == type(uint256).max;
    }
}
