package com.example.demo;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {

    private final JdbcTemplate jdbc;

    public HelloController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping("/")
    public String hello() {
        return "Hello World from Spring Boot!";
    }

    @GetMapping("/db")
    public String database() {
        jdbc.execute("CREATE TABLE IF NOT EXISTS visits ("
                + "id BIGINT AUTO_INCREMENT PRIMARY KEY, "
                + "visited_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
        jdbc.update("INSERT INTO visits () VALUES ()");
        Long count = jdbc.queryForObject("SELECT COUNT(*) FROM visits", Long.class);
        return "Connected to MySQL. Visit count: " + count;
    }
}
