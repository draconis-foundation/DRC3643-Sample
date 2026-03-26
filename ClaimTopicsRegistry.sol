// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./MTLToken3643.sol";

/**
 * @title ClaimTopicsRegistry
 * @dev 声明主题注册合约
 * 部署顺序: 第 1 个
 */
contract ClaimTopicsRegistry is IClaimTopicsRegistry, Ownable {
    uint256[] private _claimTopics;
    mapping(uint256 => bool) private _claimTopicExists;
    
    /**
     * @dev 添加声明主题
     * @param claimTopic 声明主题ID
     */
    function addClaimTopic(uint256 claimTopic) external override onlyOwner {
        require(!_claimTopicExists[claimTopic], "ClaimTopic already exists");
        _claimTopics.push(claimTopic);
        _claimTopicExists[claimTopic] = true;
        emit ClaimTopicAdded(claimTopic);
    }
    
    /**
     * @dev 移除声明主题
     * @param claimTopic 声明主题ID
     */
    function removeClaimTopic(uint256 claimTopic) external override onlyOwner {
        require(_claimTopicExists[claimTopic], "ClaimTopic doesn't exist");
        
        for (uint256 i = 0; i < _claimTopics.length; i++) {
            if (_claimTopics[i] == claimTopic) {
                _claimTopics[i] = _claimTopics[_claimTopics.length - 1];
                _claimTopics.pop();
                break;
            }
        }
        _claimTopicExists[claimTopic] = false;
        emit ClaimTopicRemoved(claimTopic);
    }
    
    /**
     * @dev 获取所有声明主题
     */
    function getClaimTopics() external view override returns (uint256[] memory) {
        return _claimTopics;
    }
}
