package com.efuel.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.efuel.model.DensityDetails;
import com.efuel.model.PreDecantationDensityCheck;

public interface PreDecantationDensityCheckRepository extends JpaRepository<PreDecantationDensityCheck, Integer> {

	Optional<PreDecantationDensityCheck> findByDensityDetailsId(Integer densityId);

	List<PreDecantationDensityCheck> findByDensityDetailsIdIn(List<Integer> densityIds);

}
