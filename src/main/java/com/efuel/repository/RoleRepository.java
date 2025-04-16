package com.efuel.repository;

import com.efuel.model.Roles;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import com.efuel.model.Role;

@Repository
public interface RoleRepository extends JpaRepository<Role, Integer> {
	Role findByRoleName(Roles roles);

	@Query("select R from Role R where R.roleName =:name")
	public Role findByRoleName(String name);

}
