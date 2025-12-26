// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.7;

contract Bank {

    // 管理员地址（将设置为多签钱包地址）
    address public owner;

    // 记录每个地址的存款金额
    mapping(address => uint256) public balances;

    // 存款前3名
    address[3] public top3;

    // 事件：管理员变更
    event OwnerChanged(address indexed oldOwner, address indexed newOwner);

    // 事件：提款
    event Withdrawal(address indexed to, uint256 amount);

    // 构造函数：部署时设置管理员
    constructor() {
        owner = msg.sender;
    }

    // 修改器：仅管理员
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    // 存款函数
    function deposit() public payable {
        require(msg.value > 0, "Must send ETH");

        // 记录存款
        balances[msg.sender] += msg.value;

        // 更新前3名
        updateTop3(msg.sender);
    }

    // 更新前3名
    function updateTop3(address user) private {
        // 检查能否进入前3名
        for (uint256 i = 0; i < 3; i++) {
            // 如果位置是空的，或者用户存款更多
            if (top3[i] == address(0) || balances[user] > balances[top3[i]]) {
                // 后面的往后挪
                if (i < 2) {
                    top3[2] = top3[1];
                    if (i < 1) {
                        top3[1] = top3[0];
                    }
                }
                // 插入当前用户
                top3[i] = user;
                break;
            }
        }
    }

    // ✨ 新增：转移管理员权限（用于设置为多签钱包）
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "Invalid address");
        address oldOwner = owner;
        owner = newOwner;
        emit OwnerChanged(oldOwner, newOwner);
    }

    // 管理员提款（多签钱包将调用此函数）
    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;
        require(amount > 0, "No balance");

        (bool success, ) = owner.call{value: amount}("");
        require(success, "Transfer failed");

        emit Withdrawal(owner, amount);
    }

    // 接收直接转账
    receive() external payable {
        deposit();
    }
}
