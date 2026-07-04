// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "./Ownable.sol";

// успадковуємо контракт Ownable 
contract Transactions is Ownable {
    
    // 2. Змінна maxTransaction для збереження максимально допустимого розміру переказу. Початкове значення – 100.
    uint public maxTransaction = 100; 
    
    // Змінну feeBasisPoints, яка визначає розмір комісії у базисних пунктах (Basis Points). Початкове значення – 100 (1%)
    uint public feeBasisPoints = 100; 
    
    // 3. Подія для логування кожного переказу між користувачами , яка містить:
    event UserTransfer(
        address indexed from,   // адресу відправника
        address indexed to,     // адресу отримувача
        uint amount,            // суму, отриману користувачем
        uint fee                // суму комісії
    );
    
    // Подія FeeChanged, яка повідомляє про зміну розміру комісії
    event FeeChanged(
        uint oldFee,
        uint newFee
    );
    
    // Функція зміни розміру комісії (доступна лише Адміну/Власнику завдяки модифікатору)
    function setFee(uint newFee) external onlyOwner {
        require(newFee <= 500, "Too big fee"); // не дозволяє встановити комісію, більшу за 5% (500 Basis Points)
        emit FeeChanged(feeBasisPoints, newFee); // викликає подію FeeChanged
        feeBasisPoints = newFee;            // дозволяє встановити новий розмір комісії
    }
    
    // 6. Функція відправки ефіру користувачу із вирахуванням комісії
    function sendPayment(address to) public payable {   // приймає Ether через payable
        
        uint amount = msg.value; // Отримуємо суму в wei, яку користувач прикріпив до транзакції (msg.value)
        
        // Перевірки валідності перед відправкою коштів
        require(to != address(0), "Bad recipient"); // перевіряє коректність адреси отримувача (адреса не 0)
        require(amount > 0, "Zero amount"); // перевіряє, що сума переказу більша за нуль
        
        // 7. МОДИФІКАЦІЯ: Перевірка ліміту максимальної транзакції
        // Оскільки amount вимірюється в wei, ми множимо maxTransaction на "1 ether"
        require(amount <= maxTransaction * 1 ether, "Exceeds max transaction limit");        
        
        uint fee = (amount * feeBasisPoints) / 10000;   // Обчислюємо розмір комісії (Сума * Пункти / 10000)
        
        // Визначаємо чисту суму, яку фактично отримає користувач після вирахування комісії
        uint netAmount = amount - fee;
        
        // Переказуємо чисті кошти отримувачу за допомогою call 
        // Комісія (fee) автоматично залишається "лежати" на балансі цього смартконтракту
        (bool ok, ) = to.call{value: netAmount}("");
        
        require(ok, "Transfer failed"); // Обов'язково перевіряємо, чи успішно пройшов переказ грошей
        
        // 8. Викликаємо подію для запису транзакції в історію блокчейну
        emit UserTransfer(msg.sender, to, amount, fee);
    }
    
    // 3) Функція withdrawFee() для зняття накопиченої комісії власником
    // Приймає параметр amountWei — суму, яку власник хоче забрати з контракту (у wei)
    function withdrawFee(uint amountWei) external onlyOwner {
        
        // Перевірка 1: Передана сума для зняття обов'язково має бути більшою за 0
        require(amountWei > 0, "Amount must be greater than zero");
        
        // Перевірка 2: Сума не повинна перевищувати загальний баланс, який є на контракті
        // address(this).balance повертає поточну кількість wei на цьому смартконтракті
        require(amountWei <= address(this).balance, "Insufficient contract balance");
        
        (bool success, ) = owner.call{value: amountWei}(""); //Переказ необхідно виконати за допомогою call
        
        require(success, "Withdrawal failed");  // Перевіряємо, чи транзакція виведення коштів завершилася успішно
    }
}