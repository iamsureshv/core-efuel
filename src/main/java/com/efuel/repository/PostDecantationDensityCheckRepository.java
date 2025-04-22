package com.efuel.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.efuel.model.DensityDetails;
import com.efuel.model.PostDecantationCheck;

public interface PostDecantationDensityCheckRepository extends JpaRepository<PostDecantationCheck, Integer> {

	Optional<PostDecantationCheck> findByDensityDetailsId(Integer densityId);

	List<PostDecantationCheck> findByDensityDetailsIdIn(List<Integer> densityIds);

}
