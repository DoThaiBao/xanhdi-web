<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đăng nhập Đối tác Tài xế - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="row justify-content-center">
        <div class="col-lg-10 col-xl-8">
            <div class="auth-shell">
                <div class="row g-0">
                    <div class="col-lg-5 auth-aside d-flex flex-column justify-content-between">
                        <div>
                            <span class="badge bg-success bg-opacity-25 text-white px-3 py-2 rounded-pill mb-3">
                                <i class="ri-steering-2-line me-1"></i> Cổng Đối tác Tài xế
                            </span>
                            <h3 class="fw-bold mb-3">Quản lý chuyến nhận &amp; thu nhập mỗi ngày</h3>
                            <p class="small text-light opacity-75 mb-4" style="line-height: 1.65;">
                                Đăng nhập bằng số điện thoại đã đăng ký để nhận cuốc sân bay, liên tỉnh hoặc kiểm tra trạng thái duyệt hồ sơ của bạn.
                            </p>
                            <ul class="list-unstyled d-grid gap-3 small mb-0">
                                <li class="d-flex gap-2"><i class="ri-checkbox-circle-fill text-success fs-6"></i><span>Theo dõi tiến độ duyệt hồ sơ trực tuyến</span></li>
                                <li class="d-flex gap-2"><i class="ri-checkbox-circle-fill text-success fs-6"></i><span>Nhận chuyến minh bạch lộ trình &amp; giá cước</span></li>
                            </ul>
                        </div>
                        <div class="pt-4 mt-4 border-top border-white border-opacity-10 small text-light opacity-75">
                            Chưa có tài khoản tài xế?
                            <a href="${ctx}/register/driver" class="text-white fw-semibold text-decoration-underline ms-1">Đăng ký ngay</a>
                        </div>
                    </div>

                    <div class="col-lg-7 p-4 p-md-5 bg-white d-flex flex-column justify-content-center">
                        <h4 class="fw-bold mb-1" style="color: var(--eco-dark);">Đăng nhập Kênh Tài xế</h4>
                        <p class="text-secondary small mb-4">Dành riêng cho đối tác tài xế đã xác thực SĐT</p>

                        <c:if test="${not empty error}">
                            <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3">
                                <div class="d-flex align-items-start gap-2">
                                    <i class="ri-error-warning-fill fs-5"></i>
                                    <div>
                                        <div><c:out value="${error}" /></div>
                                        <c:if test="${not empty redirectPortalUrl}">
                                            <a href="${ctx}${redirectPortalUrl}" class="fw-bold text-danger text-decoration-underline d-inline-block mt-1">
                                                <c:out value="${redirectPortalLabel}" /> &rarr;
                                            </a>
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </c:if>

                        <form action="${ctx}/login/driver" method="post" class="d-grid gap-3">
                            <div class="eco-input-group">
                                <label>Số điện thoại tài xế *</label>
                                <input type="tel" name="phone" class="form-control" placeholder="VD: 0902222222"
                                       maxlength="10" value="<c:out value='${fPhone}'/>" required autofocus>
                            </div>

                            <div class="eco-input-group">
                                <div class="d-flex justify-content-between align-items-center">
                                    <label class="mb-1">Mật khẩu *</label>
                                    <a href="#" class="small text-success text-decoration-none"
                                       onclick="event.preventDefault(); document.getElementById('chatToggleBtn').click();">Hỗ trợ tài xế?</a>
                                </div>
                                <div class="input-group">
                                    <input type="password" name="password" id="loginPassDriver" class="form-control"
                                           placeholder="Nhập mật khẩu" required>
                                    <button type="button" class="btn btn-eco-outline px-3"
                                            onclick="togglePassword('loginPassDriver', this)" aria-label="Hiện mật khẩu">
                                        <i class="ri-eye-line"></i>
                                    </button>
                                </div>
                            </div>

                            <button type="submit" class="btn btn-eco w-100 py-2 mt-1" style="height: 46px;">
                                Vào Kênh Tài xế <i class="ri-arrow-right-line ms-1"></i>
                            </button>
                        </form>

                        <div class="mt-4 pt-3 border-top text-center small text-secondary" style="border-color: var(--border-soft) !important;">
                            Chuyển cổng đăng nhập:
                            <a href="${ctx}/login" class="text-dark fw-semibold ms-1">Khách hàng</a> •
                            <a href="${ctx}/login/owner" class="text-dark fw-semibold">Cho thuê xe</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<script>
    function togglePassword(inputId, btn) {
        const input = document.getElementById(inputId);
        const icon = btn.querySelector('i');
        const isPass = input.type === 'password';
        input.type = isPass ? 'text' : 'password';
        icon.className = isPass ? 'ri-eye-off-line' : 'ri-eye-line';
    }
</script>
<script>
    window.addEventListener('pageshow', function (event) {
        if (event.persisted) {
            window.location.reload();
        }
    });
</script>
<jsp:include page="/WEB-INF/views/common/footer.jsp" />