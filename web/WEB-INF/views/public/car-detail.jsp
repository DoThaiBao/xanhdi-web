<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="${car.name} - Chi tiết & Đặt xe XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="mb-3 small">
        <a href="${ctx}/cars" class="text-secondary text-decoration-none"><i class="ri-arrow-left-line me-1"></i>Quay lại danh sách xe</a>
    </div>

    <c:if test="${not empty bookingError}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4 d-flex align-items-center gap-2">
            <i class="ri-error-warning-fill fs-5"></i>
            <span><c:out value="${bookingError}" /></span>
        </div>
    </c:if>

    <div class="row g-4">
        <!-- CỘT TRÁI: THÔNG TIN XE & CHỦ XE -->
        <div class="col-lg-7">
            <div class="service-tile p-0 overflow-hidden mb-4 bg-white border rounded-4 shadow-sm">
                <img src="${car.thumbnail}" class="w-100" style="max-height: 360px; object-fit: cover;" alt="<c:out value='${car.name}'/>">
                <div class="p-4">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                        <span class="eco-pill"><c:out value="${car.fuelType == 'ELECTRIC' ? 'Xe điện EV (Giảm 15%)' : 'Xe xăng'}" /></span>
                        <span class="fw-semibold small"><i class="ri-star-fill text-warning me-1"></i>${car.avgRating} •${car.tripCount} chuyến</span>
                    </div>
                    <h1 class="h3 fw-bold mb-2" style="color: var(--eco-dark);"><c:out value="${car.name}" /></h1>
                    <p class="text-secondary small mb-3"><c:out value="${car.description}" /></p>

                    <div class="row g-2 text-center small mb-3">
                        <div class="col-3"><div class="p-2 rounded-3 bg-light"><strong>${car.seats} chỗ</strong><div class="text-secondary" style="font-size:0.72rem;">Sức chứa</div></div></div>
                        <div class="col-3"><div class="p-2 rounded-3 bg-light"><strong><c:out value="${car.transmission}" /></strong><div class="text-secondary" style="font-size:0.72rem;">Hộp số</div></div></div>
                        <div class="col-3"><div class="p-2 rounded-3 bg-light"><strong>&ge; ${car.batteryOrFuelPercent}%</strong><div class="text-secondary" style="font-size:0.72rem;">Pin/Nhiên liệu</div></div></div>
                        <div class="col-3"><div class="p-2 rounded-3 bg-light"><strong><c:out value="${car.licensePlate}" /></strong><div class="text-secondary" style="font-size:0.72rem;">Biển số</div></div></div>
                    </div>

                    <div class="p-3 rounded-3 small d-flex flex-wrap justify-content-between align-items-center gap-2" style="background: var(--eco-bg);">
                        <div>
                            <span class="text-secondary">Chủ xe:</span> <strong><c:out value="${car.ownerName}" /></strong>
                            <span class="text-secondary ms-2">• Địa chỉ xe:</span> <strong><c:out value="${car.districtName},${car.provinceName}" /></strong>
                        </div>
                        <span class="badge bg-success-subtle text-success">Có biên bản giao nhận &amp; hóa đơn đầy đủ</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: CHỌN LỊCH & ĐẶT XE (KHÔNG HIỆN GIAO TẬN NƠI TẠI ĐÂY) -->
        <div class="col-lg-5">
            <div class="booking-dock bg-white border rounded-4 p-4 shadow-sm">
                <div class="d-flex justify-content-between align-items-baseline pb-3 mb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                    <div>
                        <span class="price-tag fs-4 fw-bold text-success"><fmt:formatNumber value="${car.pricePerDay}" type="number" groupingUsed="true" />đ</span>
                        <span class="small text-secondary">/ngày</span>
                    </div>
                    <span class="small text-secondary">Đệm sạc/vệ sinh: <strong>2 giờ</strong></span>
                </div>

                <div class="p-3 rounded-3 mb-3 small" style="background: #f8fafc; border: 1px solid var(--border-soft);">
                    <div class="fw-bold mb-1" style="color: var(--eco-dark);">Kiểm tra điều kiện đặt xe</div>
                    <c:choose>
                        <c:when test="${not isLoggedIn}">
                            <div class="text-danger mb-2">Bạn chưa đăng nhập tài khoản.</div>
                            <a href="${ctx}/login" class="btn btn-eco-outline btn-sm w-100">Đăng nhập để đặt xe</a>
                        </c:when>
                        <c:when test="${isSelfOwner}">
                            <div class="text-danger fw-semibold">Bạn đang đăng nhập bằng tài khoản chủ xe của chiếc xe này nên không thể tự đặt.</div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-success"><i class="ri-checkbox-circle-fill me-1"></i>Đã đăng nhập &amp; xác thực SĐT</div>
                            <div class="text-secondary" style="font-size:0.76rem;">Yêu cầu: Đủ 21 tuổi, có CCCD &amp; GPLX hợp lệ khi nhận xe.</div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <form action="${ctx}/rental/confirm" method="post" class="d-grid gap-3"
                      data-loading-text="Đang kiểm tra lịch trống &amp; chuẩn bị trang giao nhận...">
                    <input type="hidden" name="carId" value="${car.id}">

                    <div class="row g-2">
                        <div class="col-6 eco-input-group">
                               <label class="small fw-semibold">Nhận xe *</label>
                            <input type="datetime-local" name="startDate" id="startDateInput" class="form-control" required>
                        </div>
                        <div class="col-6 eco-input-group">
                            <label class="small fw-semibold">Trả xe *</label>
                            <input type="datetime-local" name="endDate" id="endDateInput" class="form-control" required>
                        </div>
                    </div>

                    <div class="eco-input-group">
                        <label class="small fw-semibold">Phương thức thanh toán &amp; xuất hóa đơn *</label>
                        <select name="paymentPlan" class="form-select" required>
                            <option value="DEPOSIT">1. Đặt cọc 30% giữ lịch — Thanh toán qua Ví / QR</option>
                            <option value="FULL">2. Thanh toán đủ 100% ngay — Thanh toán qua Ví / QR</option>
                            <option value="AT_PICKUP">3. Tới nơi mới thanh toán — Chờ chủ xe duyệt &amp; thu khi nhận xe</option>
                        </select>
                    </div>

                    <div class="form-check small">
                        <input class="form-check-input" type="checkbox" name="includeInsurance" id="includeInsurance" value="1" checked>
                        <label class="form-check-label text-secondary" for="includeInsurance">
                            Thêm <strong>Bảo hiểm vật chất chuyến đi</strong> (90.000đ/ngày, khấu trừ tối đa 2 triệu/vụ)
                        </label>
                    </div>

                    <div class="p-3 rounded-3 small" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                        <div class="d-flex justify-content-between mb-1">
                            <span>Giá gốc (1 ngày mẫu):</span>
                            <strong><fmt:formatNumber value="${sampleBaseAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between mb-1 text-success">
                            <span>Ưu đãi xe điện EV:</span>
                            <strong>-<fmt:formatNumber value="${sampleDiscountAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between pt-2 border-top fw-bold" style="border-color: #b7e6d1 !important;">
                            <span>Tạm tính (1 ngày kèm bảo hiểm):</span>
                            <span class="text-dark"><fmt:formatNumber value="${sampleTotalAmount}" type="number" groupingUsed="true" />đ</span>
                        </div>
                        <div class="text-secondary mt-1" style="font-size:0.74rem;">
                            Cọc tham chiếu (30%): <strong><fmt:formatNumber value="${sampleDepositRequired}" type="number" groupingUsed="true" />đ</strong> • Ở bước tiếp theo bạn sẽ chọn tự lấy xe hoặc giao tận nơi (tính km tự động bằng bản đồ).
                        </div>
                    </div>

                    <button type="submit" class="btn btn-eco w-100 py-2" style="height: 46px;" ${(not isLoggedIn || isSelfOwner) ? 'disabled' : ''}>
                        Đặt xe ngay <i class="ri-arrow-right-line ms-1"></i>
                    </button>
                </form>
            </div>
        </div>
    </div>
</main>

<script>
    (function () {
        const startInput = document.getElementById('startDateInput');
        const endInput = document.getElementById('endDateInput');
        function toLocalIso(d) {
            const pad = n => String(n).padStart(2, '0');
            return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate())
                 + 'T' + pad(d.getHours()) + ':' + pad(d.getMinutes());
        }
        if (startInput && !startInput.value) {
            const s = new Date(Date.now() + 3 * 3600 * 1000);
            s.setMinutes(0, 0, 0);
            startInput.value = toLocalIso(s);
        }
        if (endInput && !endInput.value) {
            const e = new Date(Date.now() + 27 * 3600 * 1000);
            e.setMinutes(0, 0, 0);
            endInput.value = toLocalIso(e);
        }
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />