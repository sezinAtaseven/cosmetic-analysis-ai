package com.cosmeticanalysis.backend.history.repository;

import com.cosmeticanalysis.backend.history.entity.ScanHistory;
import java.util.List;
import java.util.UUID;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ScanHistoryRepository extends JpaRepository<ScanHistory, Long> {

    List<ScanHistory> findByUserIdOrderByScannedAtDescIdDesc(UUID userId, Pageable pageable);
}
