<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Cổng Đội ngũ Hỗ trợ CSKH - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-5 flex-grow-1 d-flex align-items-center justify-content-center">
    <div class="bg-white border rounded-4 shadow-sm p-4 p-md-5 w-100" style="max-width: 480px; border-color: var(--border-soft) !important;">
        <div class="text-center mb-4">
            <span class="eco-pill mb-2"><i class="ri-customer-service-2-line text-success"></i> Bộ phận Chăm sóc Khách hàng</span>
            <h1 class="h4 fw-bold mb-1" style="color: var(--eco-dark);">Đăng nhập Đội ngũ Hỗ trợ</h1>
            <p class="small text-secondary mb-0">Chỉ nhân viên CSKH có mã số riêng mới được truy cập bàn xử lý khiếu nại.</p>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3">
                <i class="ri-error-warning-fill me-1"></i><c:out value="${error}" />
            </div>
        </c:if>

        <form action="${ctx}/support/login" method="post" class="d-grid gap-3">
            <div class="eco-input-group">
                <label>Mã số nhân viên CSKH</label>
                <input type="text" name="staffCode" class="form-control text-uppercase"
                       value="<c:out value='${fStaffCode}'/>" placeholder="VD: CS-001" required>
            </div>

            <div class="eco-input-group">
                <label>Số điện thoại nội bộ</label>
                <input type="text" name="phone" class="form-control"
                       value="<c:out value='${fPhone}'/>" placeholder="Nhập số điện thoại 10 số" required>
            </div>

            <div class="eco-input-group">
                <label>Mật khẩu</label>
                <input type="password" name="password" class="form-control" placeholder="Nhập mật khẩu" required>
            </div>

            <button type="submit" class="btn btn-eco w-100 py-2 fw-semibold mt-1" style="height: 46px;">
                <i class="ri-headphone-line me-1"></i>Đăng nhập Bàn Hỗ trợ
            </button>
        </form>

        <div class="mt-4 pt-3 border-top d-flex justify-content-between align-items-center small text-secondary" style="border-color: var(--border-soft) !important;">
            <span><i class="ri-lock-2-line me-1"></i>Không mở đăng ký công khai</span>
            <a href="${ctx}/admin/login" class="text-decoration-none fw-semibold text-success">
                Cổng Quản trị viên <i class="ri-arrow-right-line"></i>
            </a>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />