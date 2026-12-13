package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import com.datvathuexe.util.ImageStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Set;

@WebServlet(
        name = "MediaServlet",
        urlPatterns = {"/api/media/upload", "/api/media/latest", "/api/media/car-photos", "/media/image"}
)
@MultipartConfig(
        fileSizeThreshold = 256 * 1024,
        maxFileSize = 10 * 1024 * 1024,
        maxRequestSize = 12 * 1024 * 1024
)
public class MediaServlet extends HttpServlet {

    private static final int MAX_IMAGE_BYTES = 5 * 1024 * 1024; // 5MB
    private static final Set<String> ALLOWED_TYPES = Set.of(
            "image/jpeg", "image/jpg", "image/png", "image/webp", "image/gif"
    );

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/media/image".equals(path)) {
            handleServeImage(req, resp);
            return;
        }
        if ("/api/media/latest".equals(path)) {
            handleLatestImage(req, resp);
            return;
        }
        if ("/api/media/car-photos".equals(path)) {
            handleCarPhotos(req, resp);
            return;
        }
        resp.sendError(HttpServletResponse.SC_NOT_FOUND);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        if (!"/api/media/upload".equals(req.getServletPath())) {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Endpoint không tồn tại.\"}");
            return;
        }

        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Vui lòng đăng nhập để tải ảnh lên.\"}");
            return;
        }

        Part filePart;
        try {
            filePart = req.getPart("file");
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Tệp ảnh quá lớn hoặc yêu cầu không hợp lệ.\"}");
            return;
        }

        if (filePart == null || filePart.getSize() <= 0) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Không tìm thấy tệp ảnh tải lên.\"}");
            return;
        }

        if (filePart.getSize() > MAX_IMAGE_BYTES) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Dung lượng ảnh sau nén vượt quá 5MB.\"}");
            return;
        }

        String contentType = filePart.getContentType();
        if (contentType == null || !ALLOWED_TYPES.contains(contentType.toLowerCase())) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Chỉ hỗ trợ định dạng ảnh JPG, PNG, WEBP.\"}");
            return;
        }
        if ("image/jpg".equalsIgnoreCase(contentType)) {
            contentType = "image/jpeg";
        }

        byte[] data = readAllBytes(filePart.getInputStream());
        if (data.length == 0 || data.length > MAX_IMAGE_BYTES) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Dữ liệu ảnh không hợp lệ.\"}");
            return;
        }

        String targetType = req.getParameter("targetType");
        long targetId = parseLongSafe(req.getParameter("targetId"), 0L);
        boolean replaceOld = "true".equalsIgnoreCase(req.getParameter("replaceOld"))
                || "1".equals(req.getParameter("replaceOld"));

        String submittedName = filePart.getSubmittedFileName();
        String fileName = (submittedName != null && !submittedName.trim().isEmpty())
                ? submittedName.trim()
                : "upload.jpg";

        long imageId = ImageStore.saveImage(
                currentUser.getId(),
                targetType,
                targetId,
                fileName,
                contentType,
                data,
                replaceOld
        );

        if (imageId <= 0) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"ok\":false,\"message\":\"Không thể lưu ảnh vào cơ sở dữ liệu.\"}");
            return;
        }

        String imageUrl = req.getContextPath() + "/media/image?id=" + imageId;
        resp.getWriter().write("{\"ok\":true,\"imageId\":" + imageId
                + ",\"imageUrl\":\"" + escapeJson(imageUrl) + "\"}");
    }

    private void handleServeImage(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long id = parseLongSafe(req.getParameter("id"), -1L);
        if (id <= 0) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        ImageStore.ImageRecord rec = ImageStore.findById(id);
        if (rec == null || rec.data == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String ifNoneMatch = req.getHeader("If-None-Match");
        if (rec.etag != null && rec.etag.equals(ifNoneMatch)) {
            resp.setStatus(HttpServletResponse.SC_NOT_MODIFIED);
            return;
        }

        resp.setContentType(rec.contentType);
        resp.setContentLength(rec.data.length);
        resp.setHeader("ETag", rec.etag);
        resp.setHeader("Cache-Control", "public, max-age=604800"); // Cache 7 ngày
        resp.getOutputStream().write(rec.data);
    }

    private void handleLatestImage(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"ok\":false,\"imageUrl\":\"\"}");
            return;
        }

        String targetType = req.getParameter("targetType");
        long targetId = parseLongSafe(req.getParameter("targetId"), 0L);
        Long latestId = ImageStore.findLatestId(currentUser.getId(), targetType, targetId);
        if (latestId == null) {
            resp.getWriter().write("{\"ok\":true,\"imageId\":0,\"imageUrl\":\"\"}");
            return;
        }

        String imageUrl = req.getContextPath() + "/media/image?id=" + latestId;
        resp.getWriter().write("{\"ok\":true,\"imageId\":" + latestId
                + ",\"imageUrl\":\"" + escapeJson(imageUrl) + "\"}");
    }

    private void handleCarPhotos(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        long carId = parseLongSafe(req.getParameter("carId"), -1L);
        if (carId <= 0) {
            resp.getWriter().write("{\"ok\":false,\"photo1\":\"\",\"photo2\":\"\",\"photo3\":\"\"}");
            return;
        }

        Long[] ids = ImageStore.findOwnerCarPhotoIds(carId);
        String ctx = req.getContextPath();
        String p1 = (ids[0] != null) ? (ctx + "/media/image?id=" + ids[0]) : "";
        String p2 = (ids[1] != null) ? (ctx + "/media/image?id=" + ids[1]) : "";
        String p3 = (ids[2] != null) ? (ctx + "/media/image?id=" + ids[2]) : "";

        resp.getWriter().write("{\"ok\":true"
                + ",\"photo1\":\"" + escapeJson(p1) + "\""
                + ",\"photo2\":\"" + escapeJson(p2) + "\""
                + ",\"photo3\":\"" + escapeJson(p3) + "\"}");
    }

    private byte[] readAllBytes(InputStream in) throws IOException {
        try (InputStream is = in; ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            byte[] buf = new byte[8192];
            int n;
            while ((n = is.read(buf)) != -1) {
                out.write(buf, 0, n);
            }
            return out.toByteArray();
        }
    }

    private long parseLongSafe(String raw, long fallback) {
        if (raw == null || raw.trim().isEmpty()) {
            return fallback;
        }
        try {
            return Long.parseLong(raw.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private String escapeJson(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}