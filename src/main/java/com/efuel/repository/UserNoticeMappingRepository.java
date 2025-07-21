package com.efuel.repository;

import com.efuel.model.UserNoticeMapping;
import com.efuel.response.NotificationResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface UserNoticeMappingRepository extends JpaRepository<UserNoticeMapping,Integer> {


    @Query("SELECT u FROM UserNoticeMapping u WHERE u.receiverId = :receiverId")
    List<UserNoticeMapping> findByReceiverId(@Param("receiverId") Integer receiverId);


    @Modifying
    @Query("UPDATE UserNoticeMapping unm " +
            "SET unm.isRead = true " +
            "WHERE unm.receiverId = :userId " +
            "AND unm.notificationId IN (" +
            "   SELECT nd.id FROM NotificationDetails nd " +
            "   WHERE nd.id IN :notificationIds AND nd.petrolPumpId = :petrolPumpId" +
            ")")
    int markSelectedNotificationsAsRead(@Param("userId") Integer userId,
                                        @Param("petrolPumpId") Integer petrolPumpId,
                                        @Param("notificationIds") List<Integer> notificationIds);
}
