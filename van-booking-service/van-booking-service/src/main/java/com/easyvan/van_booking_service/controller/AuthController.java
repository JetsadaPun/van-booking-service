package com.easyvan.van_booking_service.controller;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import com.easyvan.van_booking_service.dto.UserDTO;
import com.easyvan.van_booking_service.repository.UserRepository;
import com.easyvan.van_booking_service.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final UserService userService;
    private final String jwtSecret;

    @Autowired
    public AuthController(UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            UserService userService,
            @Value("${jwt.secret}") String jwtSecret) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.userService = userService;
        this.jwtSecret = jwtSecret;
    }

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody UserDTO dto) {
        try {
            // ส่ง DTO ไปให้ Service จัดการทั้งหมด (ทั้งเช็คซ้ำ, Hash Password และบันทึก)
            userService.registerUser(dto);
            return ResponseEntity.ok("ลงทะเบียนสำเร็จ");
        } catch (RuntimeException e) {
            // รับข้อความ Error จาก Service เช่น "ชื่อผู้ใช้นี้ถูกใช้งานแล้ว"
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody UserDTO dto) {
        return userRepository.findByUsername(dto.getUsername())
                .filter(u -> passwordEncoder.matches(dto.getPassword(), u.getPassword()))
                .map(u -> {
                    // *** 2. นำ jwtSecret มาใช้งานในส่วนของการ Sign Token ***
                    String token = Jwts.builder()
                            .setSubject(u.getUsername())
                            .claim("role", u.getRole())
                            .setIssuedAt(new Date())
                            .setExpiration(new Date(System.currentTimeMillis() + 86400000))
                            .signWith(Keys.hmacShaKeyFor(jwtSecret.getBytes()), SignatureAlgorithm.HS256)
                            .compact();

                    Map<String, Object> response = new HashMap<>();
                    response.put("token", token);

                    Map<String, Object> userMap = new HashMap<>();
                    userMap.put("id", u.getId());
                    userMap.put("username", u.getUsername());
                    userMap.put("fullName", u.getFullName());
                    userMap.put("role", u.getRole());
                    userMap.put("phoneNumber", u.getPhoneNumber());

                    response.put("user", userMap);

                    return ResponseEntity.ok(response);
                })
                .orElse(ResponseEntity.status(401).body(Map.of("message", "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง")));
    }

    @PutMapping("/{userId}")
    public ResponseEntity<?> updateUser(@PathVariable Long userId, @RequestBody UserDTO dto) {
        try {
            userService.updateUser(userId, dto);
            return ResponseEntity.ok("อัปเดตข้อมูลสำเร็จ");
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}