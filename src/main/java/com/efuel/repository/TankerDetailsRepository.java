package com.efuel.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.efuel.model.TankerDetails;

public interface TankerDetailsRepository extends JpaRepository<TankerDetails, Integer> {

	void deleteByDensitydetailsId(String valueOf);

	List<TankerDetails> findByDensitydetailsId(String valueOf);

	List<TankerDetails> findByDensitydetailsIdIn(List<Integer> densityIds);

}
