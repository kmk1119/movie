// src/main/java/com/umc/movie/controller/HealthController.java
package com.umc.movie.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 로드밸런서(nginx/ALB)가 "이 서버가 요청을 받을 준비가 됐는지" 확인하는 경로입니다.
 * 로그인 없이 호출할 수 있어야 하므로 WebConfig에서 인터셉터 예외로 열어둡니다.
 */
@RestController
public class HealthController {

    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        return ResponseEntity.ok(Map.of("status", "UP"));
    }
}
