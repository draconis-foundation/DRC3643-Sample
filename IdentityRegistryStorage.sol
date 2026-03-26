// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./MTLToken3643.sol";

/**
 * @title IdentityRegistryStorage
 * @dev 身份存储合约
 * 部署顺序: 第 3 个
 */
contract IdentityRegistryStorage is IIdentityRegistryStorage, Ownable {
    // 用户地址 => 身份合约地址
    mapping(address => address) private _identities;
    // 用户地址 => 国家代码
    mapping(address => uint16) private _countries;
    // 绑定的身份注册合约
    address[] private _identityRegistries;
    mapping(address => bool) private _isIdentityRegistry;
    
    modifier onlyLinkedRegistry() {
        require(_isIdentityRegistry[msg.sender] || msg.sender == owner(), "Not authorized");
        _;
    }
    
    /**
     * @dev 添加身份到存储
     * @param userAddress 用户地址
     * @param identity 身份合约地址（可以是用户地址本身，如果不需要ONCHAINID）
     * @param country 国家代码
     */
    function addIdentityToStorage(
        address userAddress,
        address identity,
        uint16 country
    ) external override onlyLinkedRegistry {
        require(userAddress != address(0), "Invalid user address");
        require(_identities[userAddress] == address(0), "Identity already stored");
        
        _identities[userAddress] = identity;
        _countries[userAddress] = country;
        
        emit IdentityStored(userAddress, identity);
    }
    
    /**
     * @dev 从存储中移除身份
     */
    function removeIdentityFromStorage(address userAddress) external override onlyLinkedRegistry {
        require(_identities[userAddress] != address(0), "Identity not stored");
        
        address identity = _identities[userAddress];
        delete _identities[userAddress];
        delete _countries[userAddress];
        
        emit IdentityUnstored(userAddress, identity);
    }
    
    /**
     * @dev 修改用户国家
     */
    function modifyStoredInvestorCountry(address userAddress, uint16 country) external override onlyLinkedRegistry {
        require(_identities[userAddress] != address(0), "Identity not stored");
        _countries[userAddress] = country;
        emit CountryModified(userAddress, country);
    }
    
    /**
     * @dev 修改用户身份
     */
    function modifyStoredIdentity(address userAddress, address identity) external override onlyLinkedRegistry {
        require(_identities[userAddress] != address(0), "Identity not stored");
        address oldIdentity = _identities[userAddress];
        _identities[userAddress] = identity;
        emit IdentityModified(oldIdentity, identity);
    }
    
    /**
     * @dev 绑定身份注册合约
     */
    function bindIdentityRegistry(address identityRegistry) external override onlyOwner {
        require(identityRegistry != address(0), "Invalid registry address");
        require(!_isIdentityRegistry[identityRegistry], "Already bound");
        
        _identityRegistries.push(identityRegistry);
        _isIdentityRegistry[identityRegistry] = true;
        
        emit IdentityRegistryBound(identityRegistry);
    }
    
    /**
     * @dev 解绑身份注册合约
     */
    function unbindIdentityRegistry(address identityRegistry) external override onlyOwner {
        require(_isIdentityRegistry[identityRegistry], "Not bound");
        
        for (uint256 i = 0; i < _identityRegistries.length; i++) {
            if (_identityRegistries[i] == identityRegistry) {
                _identityRegistries[i] = _identityRegistries[_identityRegistries.length - 1];
                _identityRegistries.pop();
                break;
            }
        }
        
        _isIdentityRegistry[identityRegistry] = false;
        emit IdentityRegistryUnbound(identityRegistry);
    }
    
    /**
     * @dev 查询存储的身份
     */
    function storedIdentity(address userAddress) external view override returns (address) {
        return _identities[userAddress];
    }
    
    /**
     * @dev 查询存储的国家代码
     */
    function storedInvestorCountry(address userAddress) external view override returns (uint16) {
        return _countries[userAddress];
    }
    
    /**
     * @dev 获取所有绑定的身份注册合约
     */
    function linkedIdentityRegistries() external view override returns (address[] memory) {
        return _identityRegistries;
    }
}
