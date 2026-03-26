// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./MTLToken3643.sol";

/**
 * @title TrustedIssuersRegistry
 * @dev 可信发行方注册合约
 * 部署顺序: 第 2 个
 */
contract TrustedIssuersRegistry is ITrustedIssuersRegistry, Ownable {
    address[] private _trustedIssuers;
    mapping(address => bool) private _isTrustedIssuer;
    mapping(address => uint256[]) private _issuerClaimTopics;
    
    /**
     * @dev 添加可信发行方
     * @param issuer 发行方地址
     * @param claimTopics 该发行方可验证的声明主题
     */
    function addTrustedIssuer(address issuer, uint256[] calldata claimTopics) external override onlyOwner {
        require(issuer != address(0), "Invalid issuer address");
        require(!_isTrustedIssuer[issuer], "Issuer already exists");
        
        _trustedIssuers.push(issuer);
        _isTrustedIssuer[issuer] = true;
        _issuerClaimTopics[issuer] = claimTopics;
        
        emit TrustedIssuerAdded(issuer, claimTopics);
    }
    
    /**
     * @dev 移除可信发行方
     * @param issuer 发行方地址
     */
    function removeTrustedIssuer(address issuer) external override onlyOwner {
        require(_isTrustedIssuer[issuer], "Issuer doesn't exist");
        
        for (uint256 i = 0; i < _trustedIssuers.length; i++) {
            if (_trustedIssuers[i] == issuer) {
                _trustedIssuers[i] = _trustedIssuers[_trustedIssuers.length - 1];
                _trustedIssuers.pop();
                break;
            }
        }
        
        _isTrustedIssuer[issuer] = false;
        delete _issuerClaimTopics[issuer];
        
        emit TrustedIssuerRemoved(issuer);
    }
    
    /**
     * @dev 更新发行方的声明主题
     */
    function updateIssuerClaimTopics(address issuer, uint256[] calldata claimTopics) external override onlyOwner {
        require(_isTrustedIssuer[issuer], "Issuer doesn't exist");
        _issuerClaimTopics[issuer] = claimTopics;
        emit ClaimTopicsUpdated(issuer, claimTopics);
    }
    
    /**
     * @dev 获取所有可信发行方
     */
    function getTrustedIssuers() external view override returns (address[] memory) {
        return _trustedIssuers;
    }
    
    /**
     * @dev 检查是否是可信发行方
     */
    function isTrustedIssuer(address issuer) external view override returns (bool) {
        return _isTrustedIssuer[issuer];
    }
    
    /**
     * @dev 获取发行方的声明主题
     */
    function getTrustedIssuerClaimTopics(address issuer) external view override returns (uint256[] memory) {
        return _issuerClaimTopics[issuer];
    }
    
    /**
     * @dev 检查发行方是否有某个声明主题
     */
    function hasClaimTopic(address issuer, uint256 claimTopic) external view override returns (bool) {
        uint256[] memory topics = _issuerClaimTopics[issuer];
        for (uint256 i = 0; i < topics.length; i++) {
            if (topics[i] == claimTopic) {
                return true;
            }
        }
        return false;
    }
}
