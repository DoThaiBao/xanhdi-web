package com.datvathuexe.util;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.Statement;

public class ImportSqlToCloud {
    public static void main(String[] args) throws Exception {
        String sqlPath = "database/xanhdi_db.sql";
        String rawSql = Files.readString(Path.of(sqlPath), StandardCharsets.UTF_8);

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            for (String query : rawSql.split(";")) {
                String trimmed = query.trim();
                if (!trimmed.isEmpty() && !trimmed.startsWith("--")) {
                    stmt.execute(trimmed);
                }
            }
            System.out.println("Nap database len Aiven thanh cong!");
        }
    }
}