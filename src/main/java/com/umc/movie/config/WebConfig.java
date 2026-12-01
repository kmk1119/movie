// src/main/java/com/umc/movie/config/WebConfig.java
package com.umc.movie.config;

import com.umc.movie.interceptor.AuthInterceptor;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@Configuration
@RequiredArgsConstructor
public class WebConfig implements WebMvcConfigurer {

    private static final String LOCAL_FRONTEND_ORIGIN = "http://localhost:5173";

    private final AuthInterceptor authInterceptor;

    // 환경변수 FRONTEND_ORIGIN 값 (application.yaml의 cors.frontend-origin)
    @Value("${cors.frontend-origin:}")
    private String frontendOrigin;

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**") // 모든 경로에 대해
                .allowedOrigins(allowedOrigins()) // 이 출처들에서 오는 요청만 허용
                .allowedMethods("GET", "POST", "PATCH", "DELETE")
                .allowedHeaders("*");
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(authInterceptor)
                // 일단 모든 경로를 잠그고
                .addPathPatterns("/**")
                // 로그인 없이도 써야 하는 경로만 예외로 열어줍니다
                .excludePathPatterns(
                        "/auth/**",              // 로그인
                        "/members",              // 회원가입 (POST /members)
                        "/members/nickname/**",  // 닉네임 중복 체크
                        "/members/email/**",     // 이메일 중복 체크
                        "/members/*/ratings",    // 유저별 평점 조회 (누구나 볼 수 있는 목록)
                        "/health",               // 로드밸런서 헬스체크
                        "/error",                 // 스프링이 내부적으로 쓰는 경로
                        "/swagger-ui.html",      // Swagger UI로 보내주는 주소
                        "/swagger-ui/**",        // Swagger UI 화면
                        "/v3/api-docs/**"        // Swagger UI가 읽어가는 API 문서(JSON)
                );
    }

    /**
     * 로컬 개발 주소는 항상 허용하고, FRONTEND_ORIGIN에 적힌 주소를 덧붙입니다.
     * 주소를 코드에 박아 두지 않으므로 배포 주소가 바뀌어도 다시 빌드할 필요가 없습니다.
     */
    private String[] allowedOrigins() {
        List<String> origins = new ArrayList<>();
        origins.add(LOCAL_FRONTEND_ORIGIN);
        Arrays.stream(frontendOrigin.split(","))
                .map(String::trim)
                .filter(origin -> !origin.isEmpty())
                .filter(origin -> !origins.contains(origin))
                .forEach(origins::add);
        return origins.toArray(String[]::new);
    }
}
