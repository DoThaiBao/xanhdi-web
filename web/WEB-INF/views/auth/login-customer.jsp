<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đăng nhập Khách hàng - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="row justify-content-center">
        <div class="col-md-8 col-lg-5">
            <div class="auth-card-clean p-4 p-md-5 bg-white">
                <div class="text-center mb-4">
                    <span class="eco-pill mb-2"><i class="ri-user-smile-line text-success"></i> Khách hàng XanhDi</span>
                    <h3 class="fw-bold mb-1" style="color: var(--eco-dark);">Đăng nhập tài khoản</h3>
                    <p class="text-secondary small mb-0">Tiếp tục đặt xe tự lái &amp; chuyến xe có tài xế</p>
                </div>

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

                <form action="${ctx}/login" method="post" class="d-grid gap-3">
                    <div class="eco-input-group">
                        <label>Số điện thoại *</label>
                        <input type="tel" name="phone" class="form-control" placeholder="VD: 0901111111"
                               maxlength="10" value="<c:out value='${fPhone}'/>" required autofocus>
                    </div>

                    <div class="eco-input-group">
                        <div class="d-flex justify-content-between align-items-center">
                            <label class="mb-1">Mật khẩu *</label>
                            <a href="#" class="small text-success text-decoration-none"
                               onclick="event.preventDefault(); document.getElementById('chatToggleBtn').click();">Quên mật khẩu?</a>
                        </div>
                        <div class="input-group">
                            <input type="password" name="password" id="loginPassCustomer" class="form-control"
                                   placeholder="Nhập mật khẩu của bạn" required>
                            <button type="button" class="btn btn-eco-outline px-3"
                                    onclick="togglePassword('loginPassCustomer', this)" aria-label="Hiện mật khẩu">
                                <i class="ri-eye-line"></i>
                            </button>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-eco w-100 py-2 mt-1" style="height: 46px;">
                        Đăng nhập ngay <i class="ri-login-circle-line ms-1"></i>
                    </button>
                </form>

                <div class="text-center small text-secondary mt-4 pt-3 border-top" style="border-color: var(--border-soft) !important;">
                    Chưa có tài khoản khách hàng?
                    <a href="${ctx}/register" class="text-success fw-semibold text-decoration-none">Đăng ký ngay</a>
                    <div class="mt-3 p-2 rounded-3" style="background: var(--eco-bg); font-size: 0.78rem;">
                        Bạn là đối tác XanhDi?<br>
                        <a href="${ctx}/login/driver" class="text-dark fw-semibold text-decoration-none">
                            <i class="ri-steering-2-line text-success me-1"></i>Cổng Tài xế
                        </a>
                        <span class="mx-2 text-muted">•</span>
                        <a href="${ctx}/login/owner" class="text-dark fw-semibold text-decoration-none">
                            <i class="ri-car-line text-success me-1"></i>Cổng Cho thuê xe
                        </a>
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