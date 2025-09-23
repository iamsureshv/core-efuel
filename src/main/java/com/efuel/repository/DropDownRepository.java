package com.efuel.repository;

import com.efuel.model.Dropdown;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface DropDownRepository extends JpaRepository<Dropdown,Integer> {
    Optional<Dropdown> findByKey(String key);

    Optional<Dropdown> findByKeyAndValueIgnoreCase(String key, String value);
}
