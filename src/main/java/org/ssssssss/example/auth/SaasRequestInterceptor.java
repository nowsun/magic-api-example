package org.ssssssss.example.auth;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.ssssssss.magicapi.core.context.RequestEntity;
import org.ssssssss.magicapi.core.interceptor.RequestInterceptor;
import org.ssssssss.magicapi.core.model.JsonBean;

public class SaasRequestInterceptor implements RequestInterceptor {

	public static final String TENANT_ID_VARIABLE = "tenantId";
	public static final String USER_ID_VARIABLE = "userId";
	public static final String USER_NO_VARIABLE = "userNo";
	public static final String USER_NAME_VARIABLE = "userName";

	@Override
	public Object preHandle(RequestEntity requestEntity) {
		Object tenantId = requestEntity.getRequest().getAttribute(TENANT_ID_VARIABLE);
		if (!(tenantId instanceof Long)) {
			return unauthorized();
		}
		requestEntity.getMagicScriptContext().set(TENANT_ID_VARIABLE, tenantId);
		requestEntity.getMagicScriptContext().set(USER_ID_VARIABLE, requestEntity.getRequest().getAttribute(USER_ID_VARIABLE));
		requestEntity.getMagicScriptContext().set(USER_NO_VARIABLE, requestEntity.getRequest().getAttribute(USER_NO_VARIABLE));
		requestEntity.getMagicScriptContext().set(USER_NAME_VARIABLE, requestEntity.getRequest().getAttribute(USER_NAME_VARIABLE));
		return null;
	}

	private ResponseEntity<JsonBean<Void>> unauthorized() {
		return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
				.body(new JsonBean<>(401, "Bearer token is missing, expired, or invalid"));
	}
}
