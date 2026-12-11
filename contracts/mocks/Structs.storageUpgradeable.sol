// SPDX-License-Identifier: MIT
// This file was procedurally generated from scripts/generate/templates/Structs.storage.sol.eta.

pragma solidity ^0.8.31;

import {BitMaps} from "@openzeppelin/contracts/utils/structs/BitMaps.sol";
import {Checkpoints} from "@openzeppelin/contracts/utils/structs/Checkpoints.sol";
import {CircularBuffer} from "@openzeppelin/contracts/utils/structs/CircularBuffer.sol";
import {DoubleEndedQueue} from "@openzeppelin/contracts/utils/structs/DoubleEndedQueue.sol";
import {EnumerableMap} from "@openzeppelin/contracts/utils/structs/EnumerableMap.sol";
import {EnumerableSet} from "@openzeppelin/contracts/utils/structs/EnumerableSet.sol";
import {Heap} from "@openzeppelin/contracts/utils/structs/Heap.sol";
import {MerkleTree} from "@openzeppelin/contracts/utils/structs/MerkleTree.sol";
import {RateLimiter} from "@openzeppelin/contracts/utils/RateLimiter.sol";
import {TransientSlot} from "@openzeppelin/contracts/utils/TransientSlot.sol";
import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";

/*
 * These contracts store one of each struct that a library defines for use in storage. Libraries have no storage
 * layout of their own, so a change to the layout of these structs would otherwise only be caught through a contract
 * of the library that uses them, and many are used by none. Unlike the other mocks, files ending in `.storage.sol`
 * are included in the storage layout check (`scripts/checks/extract-layout.js`).
 */

contract BitMapsStorageLayoutUpgradeable is Initializable {
    function __BitMapsStorageLayout_init() internal onlyInitializing {
    }

    function __BitMapsStorageLayout_init_unchained() internal onlyInitializing {
    }
    BitMaps.BitMap private _bitMap;
}

contract CheckpointsStorageLayoutUpgradeable is Initializable {
    function __CheckpointsStorageLayout_init() internal onlyInitializing {
    }

    function __CheckpointsStorageLayout_init_unchained() internal onlyInitializing {
    }
    Checkpoints.Trace256 private _trace256;
    Checkpoints.Trace224 private _trace224;
    Checkpoints.Trace208 private _trace208;
    Checkpoints.Trace160 private _trace160;
}

contract CircularBufferStorageLayoutUpgradeable is Initializable {
    function __CircularBufferStorageLayout_init() internal onlyInitializing {
    }

    function __CircularBufferStorageLayout_init_unchained() internal onlyInitializing {
    }
    CircularBuffer.Bytes32CircularBuffer private _bytes32CircularBuffer;
}

contract DoubleEndedQueueStorageLayoutUpgradeable is Initializable {
    function __DoubleEndedQueueStorageLayout_init() internal onlyInitializing {
    }

    function __DoubleEndedQueueStorageLayout_init_unchained() internal onlyInitializing {
    }
    DoubleEndedQueue.Bytes32Deque private _bytes32Deque;
}

contract EnumerableMapStorageLayoutUpgradeable is Initializable {
    function __EnumerableMapStorageLayout_init() internal onlyInitializing {
    }

    function __EnumerableMapStorageLayout_init_unchained() internal onlyInitializing {
    }
    EnumerableMap.UintToUintMap private _uintToUintMap;
    EnumerableMap.UintToAddressMap private _uintToAddressMap;
    EnumerableMap.UintToBytes32Map private _uintToBytes32Map;
    EnumerableMap.AddressToUintMap private _addressToUintMap;
    EnumerableMap.AddressToAddressMap private _addressToAddressMap;
    EnumerableMap.AddressToBytes32Map private _addressToBytes32Map;
    EnumerableMap.Bytes32ToUintMap private _bytes32ToUintMap;
    EnumerableMap.Bytes32ToAddressMap private _bytes32ToAddressMap;
    EnumerableMap.Bytes4ToAddressMap private _bytes4ToAddressMap;
    EnumerableMap.BytesToBytesMap private _bytesToBytesMap;
}

contract EnumerableSetStorageLayoutUpgradeable is Initializable {
    function __EnumerableSetStorageLayout_init() internal onlyInitializing {
    }

    function __EnumerableSetStorageLayout_init_unchained() internal onlyInitializing {
    }
    EnumerableSet.Bytes32Set private _bytes32Set;
    EnumerableSet.Bytes4Set private _bytes4Set;
    EnumerableSet.AddressSet private _addressSet;
    EnumerableSet.UintSet private _uintSet;
    EnumerableSet.StringSet private _stringSet;
    EnumerableSet.BytesSet private _bytesSet;
}

contract HeapStorageLayoutUpgradeable is Initializable {
    function __HeapStorageLayout_init() internal onlyInitializing {
    }

    function __HeapStorageLayout_init_unchained() internal onlyInitializing {
    }
    Heap.Uint256Heap private _uint256Heap;
}

contract MerkleTreeStorageLayoutUpgradeable is Initializable {
    function __MerkleTreeStorageLayout_init() internal onlyInitializing {
    }

    function __MerkleTreeStorageLayout_init_unchained() internal onlyInitializing {
    }
    MerkleTree.Bytes32PushTree private _bytes32PushTree;
}

contract RateLimiterStorageLayoutUpgradeable is Initializable {
    function __RateLimiterStorageLayout_init() internal onlyInitializing {
    }

    function __RateLimiterStorageLayout_init_unchained() internal onlyInitializing {
    }
    RateLimiter.RefillingBucket private _refillingBucket;
    RateLimiter.SlidingWindow private _slidingWindow;
}

contract TransientSlotStorageLayoutUpgradeable is Initializable {
    function __TransientSlotStorageLayout_init() internal onlyInitializing {
    }

    function __TransientSlotStorageLayout_init_unchained() internal onlyInitializing {
    }
    TransientSlot.TAddress private _tAddress;
    TransientSlot.TBoolean private _tBoolean;
    TransientSlot.TBytes32 private _tBytes32;
    TransientSlot.TUint256 private _tUint256;
    TransientSlot.TInt256 private _tInt256;
}
