package com.efuel.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.efuel.model.DensityDetails;
import com.efuel.model.ReceiptDetails;

public interface ReceiptDetailsRepository extends JpaRepository<ReceiptDetails, Integer> {

	Optional<ReceiptDetails> findByDensityDetailsId(Integer densityId);

	List<ReceiptDetails> findByDensityDetailsIdIn(List<Integer> densityIds);

}
