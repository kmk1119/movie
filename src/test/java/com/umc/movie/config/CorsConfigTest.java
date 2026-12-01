// src/test/java/com/umc/movie/config/CorsConfigTest.java
package com.umc.movie.config;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

// FRONTEND_ORIGIN 환경변수를 준 것처럼 cors.frontend-origin 값을 넣어 서버를 띄웁니다
@SpringBootTest(properties = "cors.frontend-origin=https://movie-front.example.com")
@AutoConfigureMockMvc
class CorsConfigTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    @DisplayName("로컬 프론트(localhost:5173)의 사전 요청은 허용한다")
    void allowLocalFrontend() throws Exception {
        preflightFrom("http://localhost:5173")
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, "http://localhost:5173"));
    }

    @Test
    @DisplayName("FRONTEND_ORIGIN에 적은 배포 프론트의 사전 요청도 허용한다")
    void allowDeployedFrontend() throws Exception {
        preflightFrom("https://movie-front.example.com")
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, "https://movie-front.example.com"));
    }

    @Test
    @DisplayName("허용 목록에 없는 출처의 사전 요청은 403으로 거절한다")
    void rejectUnknownOrigin() throws Exception {
        preflightFrom("https://evil.example.com")
                .andExpect(status().isForbidden())
                .andExpect(header().doesNotExist(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN));
    }

    // 브라우저가 실제 요청 전에 보내는 CORS 사전 요청(OPTIONS)을 흉내 냅니다
    private ResultActions preflightFrom(String origin) throws Exception {
        return mockMvc.perform(options("/ratings")
                .header(HttpHeaders.ORIGIN, origin)
                .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST"));
    }
}
