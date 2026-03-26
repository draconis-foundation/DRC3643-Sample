// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./MTLToken3643.sol";

/**
 * @title MTLToken3643
 * @dev ERC-3643 代币主合约
 * 部署顺序: 第 6 个（最后）
 * 
 * 构造函数参数:
 * - _identityRegistry: IdentityRegistry 地址
 * - _compliance: ModularCompliance 地址
 * - _name: 代币名称
 * - _symbol: 代币符号
 * - _decimals: 精度
 * - _onchainID: 代币的链上身份（可以是 address(0)）
 */
contract Token is IERC3643, AgentRole {
    // ========== 代币基本信息 ==========
    string public name;
    string public symbol;
    uint8 public decimals;
    string public version = "1.0";
    address public onchainID;
    
    uint256 private _totalSupply;
    
    // ========== ERC20 存储 ==========
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    
    // ========== ERC3643 存储 ==========
    IIdentityRegistry private _identityRegistry;
    ICompliance private _compliance;
    
    bool private _paused = false;
    mapping(address => bool) private _frozen;
    mapping(address => uint256) private _frozenTokens;
    
    // ========== ERC20 事件 ==========
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    
    // ========== 修饰器 ==========
    modifier whenNotPaused() {
        require(!_paused, "Token: paused");
        _;
    }
    
    // ========== 构造函数 ==========
    constructor(
        address identityRegistry_,
        address compliance_,
        string memory name_,
        string memory symbol_,
        uint8 decimals_,
        address onchainID_
    ) {
        name = name_;
        symbol = symbol_;
        decimals = decimals_;
        onchainID = onchainID_;
        
        _identityRegistry = IIdentityRegistry(identityRegistry_);
        _compliance = ICompliance(compliance_);
    }
    
    // ========== ERC20 标准函数 ==========
    
    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }
    
    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }
    
    function transfer(address to, uint256 amount) public whenNotPaused returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }
    
    function allowance(address owner_, address spender) public view returns (uint256) {
        return _allowances[owner_][spender];
    }
    
    function approve(address spender, uint256 amount) public whenNotPaused returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }
    
    function transferFrom(address from, address to, uint256 amount) public whenNotPaused returns (bool) {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "Token: insufficient allowance");
        
        _transfer(from, to, amount);
        _approve(from, msg.sender, currentAllowance - amount);
        
        return true;
    }
    
    // ========== 内部转账逻辑 ==========
    
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "Token: transfer from zero address");
        require(to != address(0), "Token: transfer to zero address");
        require(!_frozen[from], "Token: sender is frozen");
        require(!_frozen[to], "Token: recipient is frozen");
        
        uint256 freeBalance = _balances[from] - _frozenTokens[from];
        require(freeBalance >= amount, "Token: insufficient unfrozen balance");
        
        // 验证身份
        require(_identityRegistry.isVerified(from), "Token: sender not verified");
        require(_identityRegistry.isVerified(to), "Token: recipient not verified");
        
        // 验证合规
        require(_compliance.canTransfer(from, to, amount), "Token: transfer not compliant");
        
        _balances[from] -= amount;
        _balances[to] += amount;
        
        // 通知合规合约
        _compliance.transferred(from, to, amount);
        
        emit Transfer(from, to, amount);
    }
    
    function _approve(address owner_, address spender, uint256 amount) internal {
        require(owner_ != address(0), "Token: approve from zero address");
        require(spender != address(0), "Token: approve to zero address");
        
        _allowances[owner_][spender] = amount;
        emit Approval(owner_, spender, amount);
    }
    
    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "Token: mint to zero address");
        
        _totalSupply += amount;
        _balances[account] += amount;
        
        _compliance.created(account, amount);
        
        emit Transfer(address(0), account, amount);
    }
    
    function _burn(address account, uint256 amount) internal {
        require(account != address(0), "Token: burn from zero address");
        
        uint256 freeBalance = _balances[account] - _frozenTokens[account];
        require(freeBalance >= amount, "Token: insufficient unfrozen balance");
        
        _balances[account] -= amount;
        _totalSupply -= amount;
        
        _compliance.destroyed(account, amount);
        
        emit Transfer(account, address(0), amount);
    }
    
    // ========== ERC3643 管理函数 ==========
    
    function setName(string calldata name_) external override onlyOwner {
        name = name_;
        emit UpdatedTokenInformation(name_, symbol, decimals, version, onchainID);
    }
    
    function setSymbol(string calldata symbol_) external override onlyOwner {
        symbol = symbol_;
        emit UpdatedTokenInformation(name, symbol_, decimals, version, onchainID);
    }
    
    function setOnchainID(address onchainID_) external override onlyOwner {
        onchainID = onchainID_;
        emit UpdatedTokenInformation(name, symbol, decimals, version, onchainID_);
    }
    
    function pause() external override onlyAgent {
        _paused = true;
        emit Paused(msg.sender);
    }
    
    function unpause() external override onlyAgent {
        _paused = false;
        emit Unpaused(msg.sender);
    }
    
    function setAddressFrozen(address userAddress, bool freeze) external override onlyAgent {
        _frozen[userAddress] = freeze;
        emit AddressFrozen(userAddress, freeze, msg.sender);
    }
    
    function freezePartialTokens(address userAddress, uint256 amount) external override onlyAgent {
        require(_balances[userAddress] >= _frozenTokens[userAddress] + amount, "Amount exceeds balance");
        _frozenTokens[userAddress] += amount;
        emit TokensFrozen(userAddress, amount);
    }
    
    function unfreezePartialTokens(address userAddress, uint256 amount) external override onlyAgent {
        require(_frozenTokens[userAddress] >= amount, "Amount exceeds frozen tokens");
        _frozenTokens[userAddress] -= amount;
        emit TokensUnfrozen(userAddress, amount);
    }
    
    function setIdentityRegistry(address identityRegistry_) external override onlyOwner {
        _identityRegistry = IIdentityRegistry(identityRegistry_);
        emit IdentityRegistryAdded(identityRegistry_);
    }
    
    function setCompliance(address compliance_) external override onlyOwner {
        _compliance = ICompliance(compliance_);
        emit ComplianceAdded(compliance_);
    }
    
    // ========== Mint and Burn ==========
    
    function mint(address to, uint256 amount) external override onlyAgent {
        _mintTo(to, amount);
    }
    
    function _mintTo(address to, uint256 amount) internal {
        require(_identityRegistry.isVerified(to), "Token: recipient not verified");
        require(_compliance.canTransfer(address(0), to, amount), "Token: mint not compliant");
        _mint(to, amount);
    }
    
    function burn(address userAddress, uint256 amount) external override onlyAgent {
        _burn(userAddress, amount);
    }
    
    // ========== 强制转账（用于合规执法）==========
    
    function forcedTransfer(
        address from,
        address to,
        uint256 amount
    ) external override onlyAgent returns (bool) {
        require(_balances[from] >= amount, "Insufficient balance");
        require(_identityRegistry.isVerified(to), "Token: recipient not verified");
        
        // 如果有冻结代币，先解冻
        if (_frozenTokens[from] > 0) {
            uint256 freeBalance = _balances[from] - _frozenTokens[from];
            if (freeBalance < amount) {
                uint256 tokensToUnfreeze = amount - freeBalance;
                _frozenTokens[from] -= tokensToUnfreeze;
                emit TokensUnfrozen(from, tokensToUnfreeze);
            }
        }
        
        _balances[from] -= amount;
        _balances[to] += amount;
        
        _compliance.transferred(from, to, amount);
        
        emit Transfer(from, to, amount);
        return true;
    }
    
    // ========== 钱包恢复 ==========
    
    function recoveryAddress(
        address lostWallet,
        address newWallet,
        address investorOnchainID
    ) external override onlyAgent returns (bool) {
        require(_balances[lostWallet] > 0, "No balance to recover");
        require(_identityRegistry.isVerified(newWallet), "New wallet not verified");
        
        uint256 balance = _balances[lostWallet];
        uint256 frozenAmount = _frozenTokens[lostWallet];
        
        _balances[newWallet] = balance;
        _balances[lostWallet] = 0;
        _frozenTokens[newWallet] = frozenAmount;
        _frozenTokens[lostWallet] = 0;
        _frozen[newWallet] = _frozen[lostWallet];
        _frozen[lostWallet] = false;
        
        emit Transfer(lostWallet, newWallet, balance);
        emit RecoverySuccess(lostWallet, newWallet, investorOnchainID);
        
        return true;
    }
    
    // ========== 批量操作 ==========
    
    function batchTransfer(address[] calldata toList, uint256[] calldata amounts) external override {
        require(toList.length == amounts.length, "Array length mismatch");
        for (uint256 i = 0; i < toList.length; i++) {
            transfer(toList[i], amounts[i]);
        }
    }
    
    function batchForcedTransfer(
        address[] calldata fromList,
        address[] calldata toList,
        uint256[] calldata amounts
    ) external override onlyAgent {
        require(fromList.length == toList.length && fromList.length == amounts.length, "Array length mismatch");
        for (uint256 i = 0; i < fromList.length; i++) {
            this.forcedTransfer(fromList[i], toList[i], amounts[i]);
        }
    }
    
    function batchMint(address[] calldata toList, uint256[] calldata amounts) external override onlyAgent {
        require(toList.length == amounts.length, "Array length mismatch");
        for (uint256 i = 0; i < toList.length; i++) {
            _mintTo(toList[i], amounts[i]);
        }
    }
    
    function batchBurn(address[] calldata userAddresses, uint256[] calldata amounts) external override onlyAgent {
        require(userAddresses.length == amounts.length, "Array length mismatch");
        for (uint256 i = 0; i < userAddresses.length; i++) {
            _burn(userAddresses[i], amounts[i]);
        }
    }
    
    function batchSetAddressFrozen(
        address[] calldata userAddresses,
        bool[] calldata freeze
    ) external override onlyAgent {
        require(userAddresses.length == freeze.length, "Array length mismatch");
        for (uint256 i = 0; i < userAddresses.length; i++) {
            _frozen[userAddresses[i]] = freeze[i];
            emit AddressFrozen(userAddresses[i], freeze[i], msg.sender);
        }
    }
    
    function batchFreezePartialTokens(
        address[] calldata userAddresses,
        uint256[] calldata amounts
    ) external override onlyAgent {
        require(userAddresses.length == amounts.length, "Array length mismatch");
        for (uint256 i = 0; i < userAddresses.length; i++) {
            require(_balances[userAddresses[i]] >= _frozenTokens[userAddresses[i]] + amounts[i], "Amount exceeds balance");
            _frozenTokens[userAddresses[i]] += amounts[i];
            emit TokensFrozen(userAddresses[i], amounts[i]);
        }
    }
    
    function batchUnfreezePartialTokens(
        address[] calldata userAddresses,
        uint256[] calldata amounts
    ) external override onlyAgent {
        require(userAddresses.length == amounts.length, "Array length mismatch");
        for (uint256 i = 0; i < userAddresses.length; i++) {
            require(_frozenTokens[userAddresses[i]] >= amounts[i], "Amount exceeds frozen tokens");
            _frozenTokens[userAddresses[i]] -= amounts[i];
            emit TokensUnfrozen(userAddresses[i], amounts[i]);
        }
    }
    
    // ========== 查询函数 ==========
    
    function identityRegistry() external view override returns (IIdentityRegistry) {
        return _identityRegistry;
    }
    
    function compliance() external view override returns (ICompliance) {
        return _compliance;
    }
    
    function paused() external view override returns (bool) {
        return _paused;
    }
    
    function isFrozen(address userAddress) external view override returns (bool) {
        return _frozen[userAddress];
    }
    
    function getFrozenTokens(address userAddress) external view override returns (uint256) {
        return _frozenTokens[userAddress];
    }
    
    /**
     * @dev 获取可用余额（总余额 - 冻结数量）
     */
    function freeBalanceOf(address account) external view returns (uint256) {
        return _balances[account] - _frozenTokens[account];
    }
}
