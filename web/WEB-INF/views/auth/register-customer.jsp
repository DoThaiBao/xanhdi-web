<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đăng ký tài khoản - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="row justify-content-center">
        <div class="col-md-8 col-lg-5">
            <div class="auth-card-clean p-4 p-md-5 bg-white">
                <div class="text-center mb-4">
                    <span class="eco-pill mb-2"><i class="ri-user-smile-line text-success"></i> Khách hàng XanhDi</span>
                    <h3 class="fw-bold mb-1" style="color: var(--eco-dark);">Tạo tài khoản mới</h3>
                    <p class="text-secondary small mb-0">Điền thông tin để nhận mã OTP kích hoạt ngay</p>
                </div>

                <c:if test="${not empty error}">
                    <div class="alert alert-danger py-2 px-3 small d-flex align-items-center gap-2 rounded-3 mb-3">
                        <i class="ri-error-warning-fill fs-5"></i>
                        <span><c:out value="${error}" /></span>
                    </div>
                </c:if>

                <form action="${ctx}/register" method="post" class="d-grid gap-3">
                    <div class="eco-input-group">
                        <label>Họ và tên *</label>
                        <input type="text" name="fullName" class="form-control" placeholder="Nguyễn Văn A"
                               value="<c:out value='${fFullName}'/>" required>
                    </div>

                    <div class="eco-input-group">
                        <label>Số điện thoại *</label>
                        <input type="tel" name="phone" class="form-control" placeholder="VD: 0912345678"
                               maxlength="10" value="<c:out value='${fPhone}'/>" required>
                        <div class="form-text small">Mã OTP xác thực sẽ được gửi tới số này ở bước tiếp theo.</div>
                    </div>

                    <div class="eco-input-group">
                        <label>Email (không bắt buộc)</label>
                        <input type="email" name="email" class="form-control" placeholder="email@domain.com"
                               value="<c:out value='${fEmail}'/>">
                    </div>

                    <div class="row g-3">
                        <div class="col-sm-6 eco-input-group">
                            <label>Mật khẩu *</label>
                            <input type="password" name="password" class="form-control" placeholder="Từ 8 ký tự (chữ+số)" required>
                        </div>
                        <div class="col-sm-6 eco-input-group">
                            <label>Nhập lại mật khẩu *</label>
                            <input type="password" name="confirmPassword" class="form-control" placeholder="Nhập lại mật khẩu" required>
                        </div>
                    </div>

                    <div class="form-check small">
                        <input class="form-check-input" type="checkbox" name="agreeTerms" id="agreeTerms" required>
                        <label class="form-check-label text-secondary" for="agreeTerms">
                            Tôi đồng ý với <a href="${ctx}/guide#privacy-ekyc" target="_blank" class="text-success fw-semibold">Điều khoản &amp; Chính sách bảo mật</a> của XanhDi.
                        </label>
                    </div>

                    <button type="submit" class="btn btn-eco w-100 py-2" style="height: 46px;">
                        Tiếp tục nhận mã OTP <i class="ri-arrow-right-line ms-1"></i>
                    </button>
                </form>

                <div class="text-center small text-secondary mt-4 pt-3 border-top" style="border-color: var(--border-soft) !important;">
                    Đã có tài khoản? <a href="${ctx}/login" class="text-success fw-semibold text-decoration-none">Đăng nhập</a>
                    <div class="mt-2" style="font-size: 0.78rem;">
                        Bạn muốn hợp tác?
                        <a href="${ctx}/register/driver" class="text-dark fw-semibold ms-1">Trở thành Tài xế</a> •
                        <a href="${ctx}/register/owner" class="text-dark fw-semibold">Cho thuê xe</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />