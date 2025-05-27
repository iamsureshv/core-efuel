package com.efuel.repository;

import com.efuel.model.ProfitLossExpense;
import com.efuel.response.ExpenseResponseForProfitLoss;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProfitLossExpenseRepository extends JpaRepository<ProfitLossExpense, Integer> {

    @Query("""
    SELECT new com.efuel.response.ExpenseResponseForProfitLoss(
        pe.id,
        pe.expenseType,
        pe.expenseAmount
    )
    FROM ProfitLossExpense pe
    WHERE pe.profitLossId = :profitLossId
""")
    List<ExpenseResponseForProfitLoss> findByProfitLossId(@Param("profitLossId") Integer profitLossId);


}
