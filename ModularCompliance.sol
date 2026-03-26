// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./MTLToken3643.sol";

/**
 * @title ModularCompliance
 * @dev 合规模块合约
 * 部署顺序: 第 5 个
 * 
 * 可以设置为"全通过"模式，或添加自定义规则
 */
contract ModularCompliance is ICompliance, Ownable {
    // 绑定的代币合约
    mapping(address => bool) private _tokensBound;
    address[] private _boundTokens;
    
    // 是否启用合规检查（false = 全通过）
    bool public complianceEnabled = false;
    
    // 国家黑名单
    mapping(uint16 => bool) public countryBlacklist;
    
    // 地址黑名单
    mapping(address => bool) public addressBlacklist;
    
    // 最大持有量限制（0 = 无限制）
    uint256 public maxHolding = 0;
    
    // 身份注册合约（用于查询国家）
    IIdentityRegistry public identityRegistry;
    
    event ComplianceEnabledChanged(bool enabled);
    event CountryBlacklistUpdated(uint16 country, bool blacklisted);
    event AddressBlacklistUpdated(address account, bool blacklisted);
    event MaxHoldingUpdated(uint256 maxHolding);
    
    modifier onlyToken() {
        require(_tokensBound[msg.sender], "Caller is not a bound token");
        _;
    }
    
    /**
     * @dev 绑定代币合约
     */
    function bindToken(address token) external override onlyOwner {
        require(token != address(0), "Invalid token address");
        require(!_tokensBound[token], "Token already bound");
        
        _tokensBound[token] = true;
        _boundTokens.push(token);
        
        emit TokenBound(token);
    }
    
    /**
     * @dev 解绑代币合约
     */
    function unbindToken(address token) external override onlyOwner {
        require(_tokensBound[token], "Token not bound");
        
        _tokensBound[token] = false;
        
        for (uint256 i = 0; i < _boundTokens.length; i++) {
            if (_boundTokens[i] == token) {
                _boundTokens[i] = _boundTokens[_boundTokens.length - 1];
                _boundTokens.pop();
                break;
            }
        }
        
        emit TokenUnbound(token);
    }
    
    /**
     * @dev 设置身份注册合约
     */
    function setIdentityRegistry(address _identityRegistry) external onlyOwner {
        identityRegistry = IIdentityRegistry(_identityRegistry);
    }
    
    /**
     * @dev 启用/禁用合规检查
     */
    function setComplianceEnabled(bool enabled) external onlyOwner {
        complianceEnabled = enabled;
        emit ComplianceEnabledChanged(enabled);
    }
    
    /**
     * @dev 设置国家黑名单
     */
    function setCountryBlacklist(uint16 country, bool blacklisted) external onlyOwner {
        countryBlacklist[country] = blacklisted;
        emit CountryBlacklistUpdated(country, blacklisted);
    }
    
    /**
     * @dev 设置地址黑名单
     */
    function setAddressBlacklist(address account, bool blacklisted) external onlyOwner {
        addressBlacklist[account] = blacklisted;
        emit AddressBlacklistUpdated(account, blacklisted);
    }
    
    /**
     * @dev 设置最大持有量
     */
    function setMaxHolding(uint256 _maxHolding) external onlyOwner {
        maxHolding = _maxHolding;
        emit MaxHoldingUpdated(_maxHolding);
    }
    
    /**
     * @dev 检查转账是否符合规定
     * 
     * 如果 complianceEnabled = false，总是返回 true
     */
    function canTransfer(
        address from,
        address to,
        uint256 amount
    ) external view override returns (bool) {
        // 如果禁用合规检查，直接通过
        if (!complianceEnabled) {
            return true;
        }
        
        // 检查地址黑名单
        if (addressBlacklist[from] || addressBlacklist[to]) {
            return false;
        }
        
        // 如果设置了身份注册，检查国家黑名单
        if (address(identityRegistry) != address(0)) {
            uint16 fromCountry = identityRegistry.investorCountry(from);
            uint16 toCountry = identityRegistry.investorCountry(to);
            
            if (countryBlacklist[fromCountry] || countryBlacklist[toCountry]) {
                return false;
            }
        }
        
        // 检查最大持有量（需要知道接收方当前余额）
        // 这里简化处理，实际应该查询代币合约
        
        return true;
    }
    
    /**
     * @dev 转账完成后的回调（可用于记录或触发其他逻辑）
     */
    function transferred(
        address from,
        address to,
        uint256 amount
    ) external override onlyToken {
        // 可以在这里添加转账后的逻辑
        // 例如：记录统计、触发事件等
    }
    
    /**
     * @dev 铸造完成后的回调
     */
    function created(address to, uint256 amount) external override onlyToken {
        // 铸造后的逻辑
    }
    
    /**
     * @dev 销毁完成后的回调
     */
    function destroyed(address from, uint256 amount) external override onlyToken {
        // 销毁后的逻辑
    }
    
    /**
     * @dev 检查代币是否已绑定
     */
    function isTokenBound(address token) external view override returns (bool) {
        return _tokensBound[token];
    }
    
    /**
     * @dev 获取所有绑定的代币
     */
    function getBoundTokens() external view returns (address[] memory) {
        return _boundTokens;
    }
}
