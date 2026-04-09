/**
 *
 * Author : Nguyen Trung Hieu & Nguyen Thi Phuong Linh
 * Date : 05/04/2026
 * Description : Gom logic xu ly cookie remember-me de tranh lap code.
 */
package service;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class RememberMeService {

    public static class RememberMeCredentials {

        private final String loginKey;
        private final String password;

        public RememberMeCredentials(String loginKey, String password) {
            this.loginKey = loginKey;
            this.password = password;
        }

        public String getLoginKey() {
            return loginKey;
        }

        public String getPassword() {
            return password;
        }

        public boolean isComplete() {
            return loginKey != null && password != null;
        }
    }

    public RememberMeCredentials readCredentials(HttpServletRequest request) {
        Cookie[] cookies = request.getCookies();
        String loginKey = null;
        String password = null;

        if (cookies != null) {
            for (Cookie c : cookies) {
                if ("rememberUser".equals(c.getName())) {
                    loginKey = decodeBase64(c.getValue());
                } else if ("rememberPass".equals(c.getName())) {
                    password = decodeBase64(c.getValue());
                }
            }
        }
        return new RememberMeCredentials(loginKey, password);
    }

    public void applyRememberCookies(HttpServletResponse response, String contextPath, String loginKey, String rawPassword) {
        Cookie userCookie = new Cookie("rememberUser", encodeBase64(loginKey));
        Cookie passCookie = new Cookie("rememberPass", encodeBase64(rawPassword));
        userCookie.setMaxAge(60 * 60 * 24 * 30);
        passCookie.setMaxAge(60 * 60 * 24 * 30);
        userCookie.setHttpOnly(true);
        passCookie.setHttpOnly(true);
        userCookie.setPath(contextPath);
        passCookie.setPath(contextPath);
        response.addCookie(userCookie);
        response.addCookie(passCookie);
    }

    public void clearRememberCookies(HttpServletResponse response, String contextPath) {
        Cookie userCookie = new Cookie("rememberUser", "");
        Cookie passCookie = new Cookie("rememberPass", "");
        userCookie.setMaxAge(0);
        passCookie.setMaxAge(0);
        userCookie.setPath(contextPath);
        passCookie.setPath(contextPath);
        response.addCookie(userCookie);
        response.addCookie(passCookie);
    }

    private String encodeBase64(String value) {
        if (value == null) {
            return "";
        }
        return Base64.getEncoder().encodeToString(value.getBytes(StandardCharsets.UTF_8));
    }

    private String decodeBase64(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return new String(Base64.getDecoder().decode(value), StandardCharsets.UTF_8);
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }
}
