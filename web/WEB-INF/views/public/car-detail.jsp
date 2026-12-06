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
            <div class="service-tile p-0 overflow-hidden mb-4">
                <img src="${car.thumbnail}" class="w-100" style="max-height: 360px; object-fit: cover;" alt="<c:out value='${car.name}'/>">
                <div class="p-4">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                        <span class="eco-pill"><c:out value="${car.fuelType == 'ELECTRIC' ? 'Xe điện EV (Giảm 15%)' : 'Xe xăng'}" /></span>
                        <span class="fw-semibold small"><i class="ri-star-fill text-warning me-1"></i>${car.avgRating} • ${car.tripCount} chuyến</span>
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
                            <span class="text-secondary ms-2">• Khu vực:</span> <strong><c:out value="${car.districtName}, ${car.provinceName}" /></strong>
                        </div>
                        <span class="badge bg-success-subtle text-success">Có biên bản giao nhận &amp; hóa đơn đầy đủ</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: KIỂM TRA ĐIỀU KIỆN & FORM ĐẶT + CHỌN CÁCH THANH TOÁN -->
 <!-- CỘT PHẢI: KIỂM TRA ĐIỀU KIỆN & FORM ĐẶT + CHỌN CÁCH THANH TOÁN -->
        <div class="col-lg-5">
            <div class="booking-dock">
                <div class="d-flex justify-content-between align-items-baseline pb-3 mb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                    <div>
                        <span class="price-tag fs-4"><fmt:formatNumber value="${car.pricePerDay}" type="number" groupingUsed="true" />đ</span>
                        <span class="small text-secondary">/ngày</span>
                    </div>
                    <span class="small text-secondary">Đệm sạc/vệ sinh: <strong>2 giờ</strong></span>
                </div>

                <!-- Khung kiểm tra điều kiện người dùng -->
                <div class="p-3 rounded-3 mb-3 small" style="background: #f8fafc; border: 1px solid var(--border-soft);">
                    <div class="fw-bold mb-1" style="color: var(--eco-dark);">Kiểm tra điều kiện đặt xe</div>
                    <c:choose>
                        <c:when test="${not isLoggedIn}">
                            <div class="text-danger mb-2">Bạn chưa đăng nhập tài khoản.</div>
                            <a href="${ctx}/login" class="btn btn-eco-outline btn-sm w-100">Đăng nhập để đặt xe</a>
                        </c:when>
                        <c:when test="${isSelfOwner}">
                            <div class="text-danger fw-semibold">Bạn đang đăng nhập bằng tài khoản chủ xe này nên không thể tự đặt.</div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-success"><i class="ri-checkbox-circle-fill me-1"></i>Đã đăng nhập &amp; xác thực SĐT</div>
                            <div class="text-secondary" style="font-size:0.76rem;">Yêu cầu: Đủ 21 tuổi, mang theo CCCD &amp; GPLX hợp lệ khi nhận xe.</div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <form action="${ctx}/rental/book" method="post" class="d-grid gap-3" id="bookingForm">
                    <input type="hidden" name="carId" value="${car.id}">

                    <div class="row g-2">
                        <div class="col-6 eco-input-group">
                            <label>Nhận xe *</label>
                            <input type="datetime-local" id="bkStartDate" name="startDate" class="form-control" required>
                        </div>
                        <div class="col-6 eco-input-group">
                            <label>Trả xe *</label>
                            <input type="datetime-local" id="bkEndDate" name="endDate" class="form-control" required>
                        </div>
                    </div>

                    <div class="eco-input-group">
                        <label>Hình thức nhận xe</label>
                        <select name="deliveryMode" id="deliveryMode" class="form-select">
                            <option value="SELF_PICKUP">Tự đến nhận xe (0đ)</option>
                            <option value="HOME_DELIVERY">Giao xe tận nơi (miễn phí 5km đầu, +15.000đ/km)</option>
                        </select>
                    </div>

                    <div class="eco-input-group d-none" id="deliveryAddressGroup">
                        <label>Địa chỉ giao xe &amp; khoảng cách ước tính (km)</label>
                        <input type="text" name="deliveryAddress" class="form-control mb-2" placeholder="Nhập địa chỉ nhận xe...">
                        <input type="number" id="kmEstimate" name="kmEstimate" class="form-control" value="8" min="1" max="100" placeholder="Số km ước tính">
                    </div>

                    <!-- CHỌN PHƯƠNG THỨC THANH TOÁN LINH HOẠT -->
                    <div class="eco-input-group">
                        <label>Chọn phương thức thanh toán &amp; xuất hóa đơn *</label>
                        <select name="paymentPlan" id="paymentPlan" class="form-select" required>
                            <option value="DEPOSIT">1. Đặt cọc 30% giữ lịch — Trả nốt 70% khi nhận xe</option>
                            <option value="FULL">2. Thanh toán đủ 100% ngay — Khóa lịch &amp; xuất hóa đơn đủ</option>
                            <option value="AT_PICKUP">3. Tới nơi mới thanh toán — Chờ chủ xe duyệt &amp; thu khi nhận xe</option>
                        </select>
                    </div>

                    <div class="form-check small">
                        <input class="form-check-input" type="checkbox" name="includeInsurance" id="includeInsurance" value="1" checked>
                        <label class="form-check-label text-secondary" for="includeInsurance">
                            Thêm <strong>Bảo hiểm vật chất chuyến đi</strong> (90.000đ/ngày, khấu trừ tối đa 2 triệu/vụ)
                        </label>
                    </div>

                    <!-- Bảng tính giá tự động theo lựa chọn -->
                    <div class="p-3 rounded-3 small" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                        <div class="d-flex justify-content-between mb-1">
                            <span>Giá thuê (<strong id="calcDays">1</strong> ngày):</span>
                            <strong id="calcBase"><fmt:formatNumber value="${samplePrice.baseAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between mb-1 text-success">
                            <span>Ưu đãi xe điện EV:</span>
                            <strong id="calcDiscount">-<fmt:formatNumber value="${samplePrice.discountAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between mb-1">
                            <span>Bảo hiểm &amp; giao xe:</span>
                            <strong id="calcExtra"><fmt:formatNumber value="${samplePrice.insuranceAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between pt-2 border-top fw-bold" style="border-color: #b7e6d1 !important;">
                            <span>Tổng đơn thuê:</span>
                            <span class="text-dark fs-6" id="calcTotal"><fmt:formatNumber value="${samplePrice.totalAmount}" type="number" groupingUsed="true" />đ</span>
                        </div>
                        <div class="d-flex justify-content-between mt-1 text-success fw-semibold" style="font-size:0.8rem;">
                            <span id="calcPayNowLabel">Cần thanh toán ngay (cọc 30%):</span>
                            <span id="calcPayNow"><fmt:formatNumber value="${samplePrice.depositRequired}" type="number" groupingUsed="true" />đ</span>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-eco w-100 py-2" style="height: 46px;" ${(not isLoggedIn || isSelfOwner) ? 'disabled' : ''}>
                        <i class="ri-check-double-line me-1"></i>Xác nhận đặt xe &amp; Xuất hóa đơn
                    </button>
                </form>
            </div>
        </div>
    </div>
</main>

<script>
    (function initCarDetailBooking() {
        const pricePerDay = Number('${car.pricePerDay}') || 0;
        const isEV = '${car.fuelType}' === 'ELECTRIC';

        const startEl = document.getElementById('bkStartDate');
        const endEl = document.getElementById('bkEndDate');
        const deliveryEl = document.getElementById('deliveryMode');
        const addrGroup = document.getElementById('deliveryAddressGroup');
        const kmEl = document.getElementById('kmEstimate');
        const insEl = document.getElementById('includeInsurance');
        const planEl = document.getElementById('paymentPlan');

        const pad = n => String(n).padStart(2, '0');
        const toISO = d => d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate())
                         + 'T' + pad(d.getHours()) + ':' + pad(d.getMinutes());

        const now = new Date();
        now.setMinutes(0, 0, 0);
        now.setHours(now.getHours() + 2);
        const tomorrow = new Date(now.getTime() + 24 * 60 * 60 * 1000);

        startEl.min = toISO(now);
        startEl.value = toISO(now);
        endEl.min = toISO(tomorrow);
        endEl.value = toISO(tomorrow);

        function recalc() {
            const s = new Date(startEl.value);
            const e = new Date(endEl.value);
            let mins = Math.max(240, (e - s) / 60000);
            if (isNaN(mins) || mins < 240) mins = 1440;
            const days = Math.max(1, Math.ceil(mins / 1440));

            const base = pricePerDay * days;
            let discount = 0;
            if (isEV) {
                const cap = days >= 3 ? 1500000 : 500000;
                discount = Math.min(Math.round(base * 0.15), cap);
            }
            const ins = insEl.checked ? (90000 * days) : 0;
            let deliv = 0;
            if (deliveryEl.value === 'HOME_DELIVERY') {
                const km = Math.max(0, Number(kmEl.value) || 0);
                deliv = Math.max(0, km - 5) * 15000;
            }
            const total = Math.max(0, base - discount + ins + deliv);
            const deposit = Math.round(total * 0.30);

            document.getElementById('calcDays').textContent = days;
            document.getElementById('calcBase').textContent = base.toLocaleString('vi-VN') + 'đ';
            document.getElementById('calcDiscount').textContent = '-' + discount.toLocaleString('vi-VN') + 'đ';
            document.getElementById('calcExtra').textContent = (ins + deliv).toLocaleString('vi-VN') + 'đ';
            document.getElementById('calcTotal').textContent = total.toLocaleString('vi-VN') + 'đ';

            const payNowLabel = document.getElementById('calcPayNowLabel');
            const payNowEl = document.getElementById('calcPayNow');
            if (planEl.value === 'FULL') {
                payNowLabel.textContent = 'Thanh toán ngay (100%):';
                payNowEl.textContent = total.toLocaleString('vi-VN') + 'đ';
            } else if (planEl.value === 'AT_PICKUP') {
                payNowLabel.textContent = 'Thanh toán ngay (Trả khi nhận xe):';
                payNowEl.textContent = '0đ';
            } else {
                payNowLabel.textContent = 'Cần thanh toán ngay (Cọc 30%):';
                payNowEl.textContent = deposit.toLocaleString('vi-VN') + 'đ';
            }
        }

        deliveryEl.addEventListener('change', () => {
            addrGroup.classList.toggle('d-none', deliveryEl.value !== 'HOME_DELIVERY');
            recalc();
        });
        [startEl, endEl, kmEl, insEl, planEl].forEach(el => el.addEventListener('change', recalc));
        kmEl.addEventListener('input', recalc);
        recalc();
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />