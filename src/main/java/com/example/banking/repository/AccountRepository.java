package com.example.banking.repository;

import java.math.BigDecimal;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.example.banking.domain.Account;

public interface AccountRepository extends JpaRepository<Account, Long> {
    // DML: UPDATE balance = balance - ? через native SQL
    @Modifying
    @Query(value = "UPDATE account SET balance = balance - :amount WHERE id = :id AND balance >= :amount",
            nativeQuery = true
    )
    int debit(@Param("id") Long id, @Param("amount") BigDecimal amount);

    // DML: UPDATE balance = balance + ? 
    @Modifying
    @Query(value = "UPDATE account SET balance = balance + :amount WHERE id = :id",
            nativeQuery = true
    )
    int credit(@Param("id") Long id, @Param("amount") BigDecimal amount);

    // SELECT: все счета клиента
    List<Account> findByClientId(Long clientId);

    //SELECT: агрегат - общий баланс по валюте
    @Query(value = "SELECT currency, SUM(balance) AS total FROM accounts GROUP BY currency",
            nativeQuery = true
    )
    List<Object[]> sumBalanceByCurrency();
    
    // SELECT: подзапрос - клиенты с более чем N счетами
    @Query(value = """
            SELECT c.id, c.full_name, COUNT(a.id) AS account_count
            FROM client c
            JOIN accounts a ON a.client_id = c.id
            GROUP BY c.id, c.full_name
            HAVING COUNT(a.id) > :minAccounts
            """, nativeQuery = true)
        List<Object[]>findClientsWithMoreThanNAccounts(@Param("minAccounts") int minAccounts);
} 