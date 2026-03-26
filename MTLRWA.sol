// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;


 * 已部署地址 (Draconis 主网):
 * Token: 0xE10F80fd3483a41a1EB7051E05c30D00b0F86B02
 * 


// ============ 接口定义 ============

interface IClaimTopicsRegistry {
    event ClaimTopicAdded(uint256 indexed claimTopic);
    event ClaimTopicRemoved(uint256 indexed claimTopic);
    
    function addClaimTopic(uint256 claimTopic) external;
    function removeClaimTopic(uint256 claimTopic) external;
    function getClaimTopics() external view returns (uint256[] memory);
}

interface ITrustedIssuersRegistry {
    event TrustedIssuerAdded(address indexed issuer, uint256[] claimTopics);
    event TrustedIssuerRemoved(address indexed issuer);
    event ClaimTopicsUpdated(address indexed issuer, uint256[] claimTopics);
    
    function addTrustedIssuer(address issuer, uint256[] calldata claimTopics) external;
    function removeTrustedIssuer(address issuer) external;
    function updateIssuerClaimTopics(address issuer, uint256[] calldata claimTopics) external;
    function getTrustedIssuers() external view returns (address[] memory);
    function isTrustedIssuer(address issuer) external view returns (bool);
    function getTrustedIssuerClaimTopics(address issuer) external view returns (uint256[] memory);
    function hasClaimTopic(address issuer, uint256 claimTopic) external view returns (bool);
}

interface IIdentityRegistryStorage {
    event IdentityStored(address indexed investorAddress, address indexed identity);
    event IdentityUnstored(address indexed investorAddress, address indexed identity);
    event IdentityModified(address indexed oldIdentity, address indexed newIdentity);
    event CountryModified(address indexed investorAddress, uint16 indexed country);
    event IdentityRegistryBound(address indexed identityRegistry);
    event IdentityRegistryUnbound(address indexed identityRegistry);
    
    function addIdentityToStorage(address userAddress, address identity, uint16 country) external;
    function removeIdentityFromStorage(address userAddress) external;
    function modifyStoredInvestorCountry(address userAddress, uint16 country) external;
    function modifyStoredIdentity(address userAddress, address identity) external;
    function bindIdentityRegistry(address identityRegistry) external;
    function unbindIdentityRegistry(address identityRegistry) external;
    function storedIdentity(address userAddress) external view returns (address);
    function storedInvestorCountry(address userAddress) external view returns (uint16);
    function linkedIdentityRegistries() external view returns (address[] memory);
}

interface IIdentityRegistry {
    event ClaimTopicsRegistrySet(address indexed claimTopicsRegistry);
    event IdentityStorageSet(address indexed identityStorage);
    event TrustedIssuersRegistrySet(address indexed trustedIssuersRegistry);
    event IdentityRegistered(address indexed investorAddress, address indexed identity);
    event IdentityRemoved(address indexed investorAddress, address indexed identity);
    event IdentityUpdated(address indexed oldIdentity, address indexed newIdentity);
    event CountryUpdated(address indexed investorAddress, uint16 indexed country);
    
    function registerIdentity(address userAddress, address identity, uint16 country) external;
    function deleteIdentity(address userAddress) external;
    function updateIdentity(address userAddress, address identity) external;
    function updateCountry(address userAddress, uint16 country) external;
    function setIdentityRegistryStorage(address identityRegistryStorage) external;
    function setClaimTopicsRegistry(address claimTopicsRegistry) external;
    function setTrustedIssuersRegistry(address trustedIssuersRegistry) external;
    function isVerified(address userAddress) external view returns (bool);
    function identity(address userAddress) external view returns (address);
    function investorCountry(address userAddress) external view returns (uint16);
    function identityStorage() external view returns (IIdentityRegistryStorage);
    function issuersRegistry() external view returns (ITrustedIssuersRegistry);
    function topicsRegistry() external view returns (IClaimTopicsRegistry);
}

interface ICompliance {
    event TokenBound(address indexed token);
    event TokenUnbound(address indexed token);
    
    function bindToken(address token) external;
    function unbindToken(address token) external;
    function canTransfer(address from, address to, uint256 amount) external view returns (bool);
    function transferred(address from, address to, uint256 amount) external;
    function created(address to, uint256 amount) external;
    function destroyed(address from, uint256 amount) external;
    function isTokenBound(address token) external view returns (bool);
}

interface IERC3643 {
    event UpdatedTokenInformation(string indexed newName, string indexed newSymbol, uint8 newDecimals, string newVersion, address indexed newOnchainID);
    event IdentityRegistryAdded(address indexed identityRegistry);
    event ComplianceAdded(address indexed compliance);
    event RecoverySuccess(address indexed lostWallet, address indexed newWallet, address indexed investorOnchainID);
    event AddressFrozen(address indexed userAddress, bool indexed isFrozen, address indexed owner);
    event TokensFrozen(address indexed userAddress, uint256 amount);
    event TokensUnfrozen(address indexed userAddress, uint256 amount);
    event Paused(address indexed userAddress);
    event Unpaused(address indexed userAddress);
    
    function setName(string calldata name) external;
    function setSymbol(string calldata symbol) external;
    function setOnchainID(address onchainID) external;
    function pause() external;
    function unpause() external;
    function setAddressFrozen(address userAddress, bool freeze) external;
    function freezePartialTokens(address userAddress, uint256 amount) external;
    function unfreezePartialTokens(address userAddress, uint256 amount) external;
    function setIdentityRegistry(address identityRegistry) external;
    function setCompliance(address compliance) external;
    function forcedTransfer(address from, address to, uint256 amount) external returns (bool);
    function mint(address to, uint256 amount) external;
    function burn(address userAddress, uint256 amount) external;
    function recoveryAddress(address lostWallet, address newWallet, address investorOnchainID) external returns (bool);
    function batchTransfer(address[] calldata toList, uint256[] calldata amounts) external;
    function batchForcedTransfer(address[] calldata fromList, address[] calldata toList, uint256[] calldata amounts) external;
    function batchMint(address[] calldata toList, uint256[] calldata amounts) external;
    function batchBurn(address[] calldata userAddresses, uint256[] calldata amounts) external;
    function batchSetAddressFrozen(address[] calldata userAddresses, bool[] calldata freeze) external;
    function batchFreezePartialTokens(address[] calldata userAddresses, uint256[] calldata amounts) external;
    function batchUnfreezePartialTokens(address[] calldata userAddresses, uint256[] calldata amounts) external;
    function identityRegistry() external view returns (IIdentityRegistry);
    function compliance() external view returns (ICompliance);
    function paused() external view returns (bool);
    function isFrozen(address userAddress) external view returns (bool);
    function getFrozenTokens(address userAddress) external view returns (uint256);
}

// ============ 基础合约 ============

abstract contract Ownable {
    address private _owner;
    
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    
    constructor() {
        _owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }
    
    function owner() public view returns (address) {
        return _owner;
    }
    
    modifier onlyOwner() {
        require(_owner == msg.sender, "Ownable: caller is not the owner");
        _;
    }
    
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }
}

abstract contract AgentRole is Ownable {
    mapping(address => bool) private _agents;
    
    event AgentAdded(address indexed agent);
    event AgentRemoved(address indexed agent);
    
    modifier onlyAgent() {
        require(_agents[msg.sender] || msg.sender == owner(), "AgentRole: caller is not agent");
        _;
    }
    
    function addAgent(address agent) public onlyOwner {
        require(agent != address(0), "AgentRole: agent is zero address");
        _agents[agent] = true;
        emit AgentAdded(agent);
    }
    
    function removeAgent(address agent) public onlyOwner {
        _agents[agent] = false;
        emit AgentRemoved(agent);
    }
    
    function isAgent(address agent) public view returns (bool) {
        return _agents[agent];
    }
}

// ============ Token 合约 ============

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
    
    function freeBalanceOf(address account) external view returns (uint256) {
        return _balances[account] - _frozenTokens[account];
    }
}
