// SPDX-License-Identifier: MIT
// OpenZeppelin Contracts (last updated v5.8.0-rc.0) (crosschain/CrosschainRemoteExecutor.sol)

pragma solidity ^0.8.31;

import {ERC7579Utils, Mode, CallType, ExecType} from "@openzeppelin/contracts/account/utils/draft-ERC7579Utils.sol";
import {IERC7786GatewaySource, IERC7786Recipient} from "@openzeppelin/contracts/interfaces/IERC7786.sol";
import {IERC721Receiver} from "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import {IERC1155Receiver} from "@openzeppelin/contracts/token/ERC1155/IERC1155Receiver.sol";
import {Bytes} from "@openzeppelin/contracts/utils/Bytes.sol";
import {InteroperableAddress} from "@openzeppelin/contracts/utils/draft-InteroperableAddress.sol";
import {IERC165} from "@openzeppelin/contracts/utils/introspection/IERC165.sol";
import {ERC165Upgradeable} from "../utils/introspection/ERC165Upgradeable.sol";
import {ERC7786Recipient} from "@openzeppelin/contracts/crosschain/ERC7786Recipient.sol";
import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";

/**
 * @dev Helper contract used to relay transactions received from a controller through an ERC-7786 gateway. This is
 * used by the {GovernorCrosschain} governance module for the execution of cross-chain actions.
 *
 * A {CrosschainRemoteExecutor} address can be seen as the local identity of a remote executor on another chain. It
 * holds assets and permissions for the sake of its controller.
 */
contract CrosschainRemoteExecutorUpgradeable is Initializable, IERC7786Recipient, ERC7786Recipient, ERC165Upgradeable, IERC721Receiver, IERC1155Receiver {
    using Bytes for bytes;
    using ERC7579Utils for *;

    /// @custom:storage-location erc7201:openzeppelin.storage.CrosschainRemoteExecutor
    struct CrosschainRemoteExecutorStorage {
        /// @dev Gateway used by the remote controller to relay instructions to this executor.
        address _gateway;

        /// @dev InteroperableAddress of the remote controller that is allowed to relay instructions to this executor.
        bytes _controller;
    }

    // keccak256(abi.encode(uint256(keccak256("openzeppelin.storage.CrosschainRemoteExecutor")) - 1)) & ~bytes32(uint256(0xff))
    bytes32 private constant CrosschainRemoteExecutorStorageLocation = 0xc94e33a15f57bbc0c5cbe7e25f8dc0896436959887c81a5d1bd05a73aa47bf00;

    function _getCrosschainRemoteExecutorStorage() private pure returns (CrosschainRemoteExecutorStorage storage $) {
        assembly {
            $.slot := CrosschainRemoteExecutorStorageLocation
        }
    }

    /// @dev Emitted when the gateway or controller of this remote executor is updated.
    event CrosschainControllerSet(address gateway, bytes controller);

    /// @dev Reverted when a non-controller tries to relay instructions to this executor.
    error AccessRestricted();

    function initialize(address initialGateway, bytes memory initialController) public virtual initializer {
        __CrosschainRemoteExecutor_init(initialGateway, initialController);
    }
    /**
     * @dev Sets the initial gateway and controller.
     *
     * IMPORTANT: `initialController` must be byte-for-byte identical to the sender reported by `initialGateway` for
     * the controller (typically `InteroperableAddress.formatEvmV1(chainid, addr)` for EVM chains). Encodings that
     * decode to the same address but differ in bytes (e.g. a chain reference with leading zeros, or no chain
     * reference) are accepted but never authorized. A mismatch permanently prevents the executor from receiving
     * instructions, including the ones that would {reconfigure} it.
     */
    function __CrosschainRemoteExecutor_init(address initialGateway, bytes memory initialController) internal onlyInitializing {
        __CrosschainRemoteExecutor_init_unchained(initialGateway, initialController);
    }

    function __CrosschainRemoteExecutor_init_unchained(address initialGateway, bytes memory initialController) internal onlyInitializing {
        _setup(initialGateway, initialController);
    }

    /// @dev Accepts native currency sent to the executor, such as withdrawal payouts.
    receive() external payable virtual {}

    /// @inheritdoc IERC165
    function supportsInterface(bytes4 interfaceId) public view virtual override(IERC165, ERC165Upgradeable) returns (bool) {
        return interfaceId == type(IERC1155Receiver).interfaceId || super.supportsInterface(interfaceId);
    }

    /// @inheritdoc IERC721Receiver
    function onERC721Received(address, address, uint256, bytes memory) public virtual returns (bytes4) {
        return this.onERC721Received.selector;
    }

    /// @inheritdoc IERC1155Receiver
    function onERC1155Received(address, address, uint256, uint256, bytes memory) public virtual returns (bytes4) {
        return this.onERC1155Received.selector;
    }

    /// @inheritdoc IERC1155Receiver
    function onERC1155BatchReceived(
        address,
        address,
        uint256[] memory,
        uint256[] memory,
        bytes memory
    ) public virtual returns (bytes4) {
        return this.onERC1155BatchReceived.selector;
    }

    /// @dev Accessor that returns the address of the gateway used by this remote executor.
    function gateway() public view virtual returns (address) {
        CrosschainRemoteExecutorStorage storage $ = _getCrosschainRemoteExecutorStorage();
        return $._gateway;
    }

    /**
     * @dev Accessor that returns the interoperable address of the controller allowed to relay instructions to this
     * remote executor.
     */
    function controller() public view virtual returns (bytes memory) {
        CrosschainRemoteExecutorStorage storage $ = _getCrosschainRemoteExecutorStorage();
        return $._controller;
    }

    /**
     * @dev Endpoint allowing the controller to reconfigure the executor. This must be called by the executor itself
     * following an instruction from the controller.
     *
     * IMPORTANT: `newController` must be byte-for-byte identical to the sender reported by `newGateway` for the
     * controller (typically `InteroperableAddress.formatEvmV1(chainid, addr)` for EVM chains). A mismatch permanently
     * prevents the executor from receiving instructions, including the ones that would reconfigure it again.
     */
    function reconfigure(address newGateway, bytes memory newController) public virtual {
        require(msg.sender == address(this), AccessRestricted());
        _setup(newGateway, newController);
    }

    /// @dev Internal setter to reconfigure the gateway and controller.
    function _setup(address gateway_, bytes memory controller_) internal virtual {
        CrosschainRemoteExecutorStorage storage $ = _getCrosschainRemoteExecutorStorage();
        // Sanity check, this should revert if gateway is not an ERC-7786 implementation. Note that since
        // supportsAttribute returns data, accounts without code would fail that test (nothing returned).
        IERC7786GatewaySource(gateway_).supportsAttribute(bytes4(0));

        // Reject controllers that are not well-formed ERC-7930 addresses (malformed, trailing bytes or invalid address
        // length). This does not guarantee that the controller matches the sender encoding used by the gateway (see
        // _isAuthorizedGateway), which compares bytes exactly.
        (bytes2 chainType, , bytes memory addr) = InteroperableAddress.parseV1(controller_, true);
        require(
            InteroperableAddress.isValidAddressLength(chainType, addr),
            InteroperableAddress.InteroperableAddressParsingError(controller_)
        );

        $._gateway = gateway_;
        $._controller = controller_;

        emit CrosschainControllerSet(gateway_, controller_);
    }

    /// @inheritdoc ERC7786Recipient
    function _isAuthorizedGateway(
        address instance,
        bytes calldata sender
    ) internal view virtual override returns (bool) {
        return gateway() == instance && controller().equal(sender);
    }

    /// @inheritdoc ERC7786Recipient
    function _processMessage(
        address /*gateway*/,
        bytes32 /*receiveId*/,
        bytes calldata /*sender*/,
        bytes calldata payload
    ) internal virtual override {
        // split payload
        (CallType callType, ExecType execType, , ) = Mode.wrap(bytes32(payload[0x00:0x20])).decodeMode();
        bytes calldata executionCalldata = payload[0x20:];

        if (callType == ERC7579Utils.CALLTYPE_SINGLE) {
            executionCalldata.execSingle(execType);
        } else if (callType == ERC7579Utils.CALLTYPE_BATCH) {
            executionCalldata.execBatch(execType);
        } else if (callType == ERC7579Utils.CALLTYPE_DELEGATECALL) {
            executionCalldata.execDelegateCall(execType);
        } else revert ERC7579Utils.ERC7579UnsupportedCallType(callType);
    }
}
