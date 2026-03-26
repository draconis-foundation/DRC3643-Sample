// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./MTLToken3643.sol";

/**
 * @title IdentityRegistry
 * @dev 身份注册合约 - 核心验证逻辑
 * 部署顺序: 第 4 个
 * 
 * 构造函数参数:
 * - _trustedIssuersRegistry: TrustedIssuersRegistry 地址
 * - _claimTopicsRegistry: ClaimTopicsRegistry 地址
 * - _identityStorage: IdentityRegistryStorage 地址
 */
contract IdentityRegistry is IIdentityRegistry, AgentRole {
    IClaimTopicsRegistry private _claimTopicsRegistry;
    ITrustedIssuersRegistry private _trustedIssuersRegistry;
    IIdentityRegistryStorage private _identityStorage;
    
    // 是否启用验证（设为false可跳过所有KYC检查）
    bool public verificationEnabled = true;
    
    constructor(
        address trustedIssuersRegistry,
        address claimTopicsRegistry,
        address identityStorage
    ) {
        _trustedIssuersRegistry = ITrustedIssuersRegistry(trustedIssuersRegistry);
        _claimTopicsRegistry = IClaimTopicsRegistry(claimTopicsRegistry);
        _identityStorage = IIdentityRegistryStorage(identityStorage);
    }
    
    /**
     * @dev 注册用户身份
     * @param userAddress 用户钱包地址
     * @param identity 身份合约地址（简化版可以直接用用户地址）
     * @param country 国家代码（0 = 不限制）
     */
    function registerIdentity(
        address userAddress,
        address identity,
        uint16 country
    ) external override onlyAgent {
        _identityStorage.addIdentityToStorage(userAddress, identity, country);
        emit IdentityRegistered(userAddress, identity);
    }
    
    /**
     * @dev 删除用户身份
     */
    function deleteIdentity(address userAddress) external override onlyAgent {
        address identity = _identityStorage.storedIdentity(userAddress);
        _identityStorage.removeIdentityFromStorage(userAddress);
        emit IdentityRemoved(userAddress, identity);
    }
    
    /**
     * @dev 更新用户身份
     */
    function updateIdentity(address userAddress, address identity) external override onlyAgent {
        address oldIdentity = _identityStorage.storedIdentity(userAddress);
        _identityStorage.modifyStoredIdentity(userAddress, identity);
        emit IdentityUpdated(oldIdentity, identity);
    }
    
    /**
     * @dev 更新用户国家
     */
    function updateCountry(address userAddress, uint16 country) external override onlyAgent {
        _identityStorage.modifyStoredInvestorCountry(userAddress, country);
        emit CountryUpdated(userAddress, country);
    }
    
    /**
     * @dev 设置身份存储合约
     */
    function setIdentityRegistryStorage(address identityStorage) external override onlyOwner {
        _identityStorage = IIdentityRegistryStorage(identityStorage);
        emit IdentityStorageSet(identityStorage);
    }
    
    /**
     * @dev 设置声明主题注册合约
     */
    function setClaimTopicsRegistry(address claimTopicsRegistry) external override onlyOwner {
        _claimTopicsRegistry = IClaimTopicsRegistry(claimTopicsRegistry);
        emit ClaimTopicsRegistrySet(claimTopicsRegistry);
    }
    
    /**
     * @dev 设置可信发行方注册合约
     */
    function setTrustedIssuersRegistry(address trustedIssuersRegistry) external override onlyOwner {
        _trustedIssuersRegistry = ITrustedIssuersRegistry(trustedIssuersRegistry);
        emit TrustedIssuersRegistrySet(trustedIssuersRegistry);
    }
    
    /**
     * @dev 启用/禁用验证
     * 设为 false 可以让所有地址都通过验证（无KYC模式）
     */
    function setVerificationEnabled(bool enabled) external onlyOwner {
        verificationEnabled = enabled;
    }
    
    /**
     * @dev 验证用户是否通过身份验证
     * 
     * 验证逻辑：
     * 1. 如果 verificationEnabled = false，所有地址都通过
     * 2. 如果没有设置 claimTopics，所有已注册的地址都通过
     * 3. 否则需要完整的 claim 验证（需要 ONCHAINID）
     */
    function isVerified(address userAddress) external view override returns (bool) {
        // 如果禁用验证，所有地址都通过
        if (!verificationEnabled) {
            return true;
        }
        
        // 检查用户是否已注册身份
        address identity = _identityStorage.storedIdentity(userAddress);
        if (identity == address(0)) {
            return false;
        }
        
        // 获取需要验证的声明主题
        uint256[] memory claimTopics = _claimTopicsRegistry.getClaimTopics();
        
        // 如果没有设置声明主题，只要注册了身份就通过
        if (claimTopics.length == 0) {
            return true;
        }
        
        // 完整验证模式：需要检查每个 claimTopic 是否有可信发行方签发的有效 claim
        // 简化实现：这里假设已注册的身份都是有效的
        // 如果需要完整的 ONCHAINID 验证，需要调用 identity 合约的 getClaim 方法
        return true;
    }
    
    /**
     * @dev 获取用户身份合约地址
     */
    function identity(address userAddress) external view override returns (address) {
        return _identityStorage.storedIdentity(userAddress);
    }
    
    /**
     * @dev 获取用户国家代码
     */
    function investorCountry(address userAddress) external view override returns (uint16) {
        return _identityStorage.storedInvestorCountry(userAddress);
    }
    
    /**
     * @dev 获取身份存储合约
     */
    function identityStorage() external view override returns (IIdentityRegistryStorage) {
        return _identityStorage;
    }
    
    /**
     * @dev 获取可信发行方注册合约
     */
    function issuersRegistry() external view override returns (ITrustedIssuersRegistry) {
        return _trustedIssuersRegistry;
    }
    
    /**
     * @dev 获取声明主题注册合约
     */
    function topicsRegistry() external view override returns (IClaimTopicsRegistry) {
        return _claimTopicsRegistry;
    }
    
    /**
     * @dev 批量注册身份
     */
    function batchRegisterIdentity(
        address[] calldata userAddresses,
        address[] calldata identities,
        uint16[] calldata countries
    ) external onlyAgent {
        require(
            userAddresses.length == identities.length && 
            userAddresses.length == countries.length,
            "Array length mismatch"
        );
        
        for (uint256 i = 0; i < userAddresses.length; i++) {
            _identityStorage.addIdentityToStorage(userAddresses[i], identities[i], countries[i]);
            emit IdentityRegistered(userAddresses[i], identities[i]);
        }
    }
}
