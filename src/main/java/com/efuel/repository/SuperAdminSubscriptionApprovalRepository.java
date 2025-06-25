package com.efuel.repository;

import com.efuel.model.SuperAdminSubscriptionApproval;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SuperAdminSubscriptionApprovalRepository extends JpaRepository<SuperAdminSubscriptionApproval, Integer> {
    /**
     * Finds a SuperAdminSubscriptionApproval by petrol pump ID.
     *
     * @param petrolPumpId the ID of the petrol pump
     * @return the SuperAdminSubscriptionApproval associated with the given petrol pump ID, or null if not found
     */
    @Query("SELECT s FROM SuperAdminSubscriptionApproval s WHERE s.petrolPumpId = :petrolPumpId AND LOWER(s.status) = 'pending'")
    SuperAdminSubscriptionApproval findByPetrolPumpIdAndStatusPending(@Param("petrolPumpId") Integer petrolPumpId);

    /**
     * Finds all SuperAdminSubscriptionApprovals with a specific status.
     *
     * @param pending the status to filter by
     * @return a list of SuperAdminSubscriptionApprovals with the specified status
     */
    @Query("SELECT s FROM SuperAdminSubscriptionApproval s WHERE LOWER(s.status) = :status")
    List<SuperAdminSubscriptionApproval> findAllByStatus(@Param("status") String status);
}
