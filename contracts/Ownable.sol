// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30; 

// абстрактний контракт Ownable, який реалізує механізм власника контракту
abstract contract Ownable {
    // 1. Змінна owner, у якій зберігається адреса власника контракту
    address public owner;
    
    // 2. Подія OwnerChanged, яка викликається при зміні власника
    event OwnerChanged(address indexed oldOwner, address indexed newOwner);
    
    // 3. Конструктор, який виконується ОДИН раз під час деплою контракту
    constructor() {
        // автоматично встановлює власником адресу, що виконала деплой контракту (msg.sender)
        owner = msg.sender;
        // викликає подію OwnerChanged, передаючи попередню адресу address(0) та нового власника
        emit OwnerChanged(address(0), msg.sender);
    }
    
    // 4. Модифікатор onlyOwner, який дозволяє виконувати певні функції лише власнику контракту
    modifier onlyOwner() {      
        require(msg.sender == owner, "Not an owner");
        _; // продовжити виконання тіла самої функції
    }
    
    // 5. Функцію changeOwner(address newOwner), яка:
    function changeOwner(address newOwner) external onlyOwner {        
        require(newOwner != address(0), "Zero address"); // не дозволяє встановлювати нульову адресу        
        emit OwnerChanged(owner, newOwner); // змінює власника
        owner = newOwner; // викликає подію про зміну власника
    }
    
    // 6. Додатковf функцію sender(), яка повертає адресу msg.sender
    function sender() external view returns(address) {
        return msg.sender;
    }
}