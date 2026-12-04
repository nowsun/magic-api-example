package org.ssssssss.example.auth;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public class AccessKeyRepository {

	private static final String FIND_ACTIVE_SQL =
			"select tenant_id, user_id, user_no, user_name, access_key_secret_hash from magic_api_access " +
			"where access_key_id = ? and status = 1 " +
			"and (expires_at is null or expires_at > current_timestamp)";

	private final JdbcTemplate jdbcTemplate;

	public AccessKeyRepository(JdbcTemplate jdbcTemplate) {
		this.jdbcTemplate = jdbcTemplate;
	}

	public Optional<AccessKeyRecord> findActive(String accessKeyId) {
		List<AccessKeyRecord> results = jdbcTemplate.query(FIND_ACTIVE_SQL,
				(resultSet, rowNumber) -> new AccessKeyRecord(
						resultSet.getLong("tenant_id"),
						resultSet.getObject("user_id", Long.class),
						resultSet.getString("user_no"),
						resultSet.getString("user_name"),
						resultSet.getString("access_key_secret_hash")),
				accessKeyId);
		return results.isEmpty() ? Optional.empty() : Optional.of(results.get(0));
	}

	public static final class AccessKeyRecord {
		private final long tenantId;
		private final Long userId;
		private final String userNo;
		private final String userName;
		private final String secretHash;

		public AccessKeyRecord(long tenantId, Long userId, String userNo, String userName, String secretHash) {
			this.tenantId = tenantId;
			this.userId = userId;
			this.userNo = userNo;
			this.userName = userName;
			this.secretHash = secretHash;
		}

		public long getTenantId() {
			return tenantId;
		}

		public Long getUserId() {
			return userId;
		}

		public String getUserNo() {
			return userNo;
		}

		public String getUserName() {
			return userName;
		}

		public String getSecretHash() {
			return secretHash;
		}
	}
}
