package com.datvathuexe.controller;

import com.datvathuexe.util.CarStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.text.Normalizer;
import java.util.Map;

@WebServlet(name = "LocationApiServlet", urlPatterns = {"/api/location/save", "/api/location/current"})
public class LocationApiServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession(false);

        Integer provId = session != null ? (Integer) session.getAttribute("USER_PROVINCE_ID") : null;
        String provName = session != null ? (String) session.getAttribute("USER_PROVINCE_NAME") : null;
        String address = session != null ? (String) session.getAttribute("USER_ADDRESS") : null;
        Double lat = session != null ? (Double) session.getAttribute("USER_LAT") : null;
        Double lng = session != null ? (Double) session.getAttribute("USER_LNG") : null;

        // Trả kèm danh sách Tỉnh/Thành phố hiện có trong CSDL để hiển thị trên Modal chọn khu vực
        StringBuilder provJson = new StringBuilder("[");
        boolean first = true;
        for (Map.Entry<Integer, String> e : CarStore.getProvinces().entrySet()) {
            if (!first) provJson.append(',');
            first = false;
            provJson.append("{\"id\":").append(e.getKey())
                    .append(",\"name\":\"").append(esc(e.getValue())).append("\"}");
        }
        provJson.append("]");

        boolean hasLoc = provId != null && provName != null && !provName.isEmpty();
        String json = "{"
                + "\"ok\":true,"
                + "\"hasLocation\":" + hasLoc + ","
                + "\"provinceId\":" + (provId != null ? provId : 0) + ","
                + "\"provinceName\":\"" + esc(provName) + "\","
                + "\"address\":\"" + esc(address) + "\","
                + "\"lat\":" + (lat != null ? lat : "null") + ","
                + "\"lng\":" + (lng != null ? lng : "null") + ","
                + "\"provinces\":" + provJson
                + "}";
        response.getWriter().write(json);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String rawProvId = trim(request.getParameter("provinceId"));
        String rawProvName = trim(request.getParameter("provinceName"));
        String address = trim(request.getParameter("address"));
        Double lat = parseDoubleOrNull(request.getParameter("lat"));
        Double lng = parseDoubleOrNull(request.getParameter("lng"));

        Integer matchedId = null;
        String matchedName = null;
        Map<Integer, String> provinces = CarStore.getProvinces();

        // 1. Ưu tiên khớp theo provinceId nếu khách chọn trực tiếp
        if (!rawProvId.isEmpty()) {
            try {
                int pid = Integer.parseInt(rawProvId);
                if (provinces.containsKey(pid)) {
                    matchedId = pid;
                    matchedName = provinces.get(pid);
                }
            } catch (NumberFormatException ignored) {}
        }

        // 2. Nếu định vị GPS trả về tên tỉnh/địa chỉ -> tự so khớp không dấu với danh sách tỉnh của hệ thống
        if (matchedId == null) {
            String probe = normalize(rawProvName + " " + address);
            for (Map.Entry<Integer, String> e : provinces.entrySet()) {
                String cleanP = normalize(e.getValue())
                        .replace("tp.", "").replace("tp ", "").replace("thanh pho ", "").replace("tinh ", "").trim();
                if (!cleanP.isEmpty() && probe.contains(cleanP)) {
                    matchedId = e.getKey();
                    matchedName = e.getValue();
                    break;
                }
            }
            // Hỗ trợ nhận diện thêm các biến thể tên cũ/phổ biến
            if (matchedId == null) {
                if (probe.contains("thua thien") || probe.contains("hue")) {
                    matchedId = findIdByKeyword(provinces, "hue");
                } else if (probe.contains("sai gon") || probe.contains("ho chi minh") || probe.contains("hcm")) {
                    matchedId = findIdByKeyword(provinces, "ho chi minh");
                } else if (probe.contains("da nang")) {
                    matchedId = findIdByKeyword(provinces, "da nang");
                } else if (probe.contains("ha noi")) {
                    matchedId = findIdByKeyword(provinces, "ha noi");
                } else if (probe.contains("can tho")) {
                    matchedId = findIdByKeyword(provinces, "can tho");
                }
                if (matchedId != null) matchedName = provinces.get(matchedId);
            }
        }

        if (matchedId == null || matchedName == null) {
            response.getWriter().write("{\"ok\":false,\"message\":\"Khu vực của bạn chưa khớp tỉnh/thành hỗ trợ. Vui lòng chọn thủ công trong danh sách.\"}");
            return;
        }

        HttpSession session = request.getSession(true);
        session.setAttribute("USER_PROVINCE_ID", matchedId);
        session.setAttribute("USER_PROVINCE_NAME", matchedName);
        if (!address.isEmpty()) session.setAttribute("USER_ADDRESS", address);
        if (lat != null && lng != null) {
            session.setAttribute("USER_LAT", lat);
            session.setAttribute("USER_LNG", lng);
        }

        String json = "{"
                + "\"ok\":true,"
                + "\"provinceId\":" + matchedId + ","
                + "\"provinceName\":\"" + esc(matchedName) + "\","
                + "\"address\":\"" + esc(address) + "\","
                + "\"lat\":" + (lat != null ? lat : "null") + ","
                + "\"lng\":" + (lng != null ? lng : "null")
                + "}";
        response.getWriter().write(json);
    }

    private Integer findIdByKeyword(Map<Integer, String> provinces, String kw) {
        for (Map.Entry<Integer, String> e : provinces.entrySet()) {
            if (normalize(e.getValue()).contains(kw)) return e.getKey();
        }
        return null;
    }

    private String normalize(String s) {
        if (s == null) return "";
        String n = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{M}", "");
        return n.replace('đ', 'd').replace('Đ', 'D').toLowerCase().trim();
    }

    private Double parseDoubleOrNull(String s) {
        if (s == null || s.trim().isEmpty()) return null;
        try { return Double.parseDouble(s.trim()); } catch (Exception e) { return null; }
    }

    private String trim(String s) { return s == null ? "" : s.trim(); }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ");
    }
}