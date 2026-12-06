<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Chọn xe có tài xế riêng - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-steering-2-line text-success"></i> Thuê xe có tài xế riêng đích danh</span>
            <h1 class="fw-bold fs-3 mb-0" style="color: var(--eco-dark);">Chọn đúng chiếc xe &amp; tài xế bạn muốn đi</h1>
            <p class="small text-secondary mb-0 mt-1">
                Hệ thống tự động kiểm tra lịch trình &amp; thời gian quay đầu của từng tài xế. Họ tên đầy đủ và SĐT chỉ mở khóa sau khi đặt thành công.
            </p>
        </div>
        <a href="${ctx}/customer/rides" class="btn btn-eco-outline btn-sm">
            <i class="ri-route-line me-1"></i>Chuyến xe đã đặt của tôi
        </a>
    </div>

    <!-- THANH LỌC LỊCH TRÌNH ĐỂ KIỂM TRA KHẢ THI NGAY -->
    <div class="booking-dock mb-4">
        <form action="${ctx}/ride/book" method="get" class="row g-3 align-items-end">
            <div class="col-6 col-md-2 eco-input-group">
                <label>Tỉnh / Thành phố</label>
                <select name="province" class="form-select">
                    <option value="">Toàn quốc</option>
                    <c:forEach var="p" items="${provinces}">
                        <option value="${p.value}" ${selectedProvince == p.value ? 'selected' : ''}><c:out value="${p.value}" /></option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-6 col-md-2 eco-input-group">
                <label>Loại chuyến</label>
                <select name="tripType" class="form-select">
                    <option value="ONE_WAY" ${selectedTripType == 'ONE_WAY' ? 'selected' : ''}>Một chiều</option>
                    <option value="ROUND_TRIP" ${selectedTripType == 'ROUND_TRIP' ? 'selected' : ''}>Khứ hồi (-15%)</option>
                    <option value="AIRPORT" ${selectedTripType == 'AIRPORT' ? 'selected' : ''}>Đưa đón sân bay</option>
                </select>
            </div>
            <div class="col-6 col-md-2 eco-input-group">
                <label>Dòng xe</label>
                <select name="vehicleClass" class="form-select">
                    <option value="ALL" ${selectedVehicleClass == 'ALL' ? 'selected' : ''}>Tất cả (40 xe)</option>
                    <option value="EV_5" ${selectedVehicleClass == 'EV_5' ? 'selected' : ''}>Xe điện 5 chỗ (10)</option>
                    <option value="EV_7" ${selectedVehicleClass == 'EV_7' ? 'selected' : ''}>Xe điện 7 chỗ (10)</option>
                    <option value="GAS_5" ${selectedVehicleClass == 'GAS_5' ? 'selected' : ''}>Xe xăng 5 chỗ (10)</option>
                    <option value="GAS_7" ${selectedVehicleClass == 'GAS_7' ? 'selected' : ''}>Xe xăng 7 chỗ (10)</option>
                </select>
            </div>
            <div class="col-6 col-md-2 eco-input-group">
                <label>Quãng đường (km)</label>
                <input type="number" name="distanceKm" class="form-control" value="${selectedKm}" min="2" max="500">
            </div>
            <div class="col-md-2 eco-input-group">
                <label>Giờ đón dự kiến</label>
                <input type="datetime-local" name="pickupTime" class="form-control" value="${selectedTimeISO}">
            </div>
            <div class="col-md-2">
                <button type="submit" class="btn btn-eco w-100" style="height: 46px;">
                    <i class="ri-calendar-check-line me-1"></i>Kiểm tra lịch
                </button>
            </div>
        </form>
    </div>

    <div class="d-flex justify-content-between align-items-center small text-secondary mb-3">
        <span>Tìm thấy <strong>${driverCards != null ? driverCards.size() : 0}</strong> xe có tài xế phù hợp</span>
        <span>Ưu tiên hiển thị xe sẵn sàng đón &amp; độ chuyên cần cao</span>
    </div>

    <!-- DANH SÁCH THẺ XE + TÀI XẾ -->
    <div class="row g-4" id="driverCardsGrid">
        <c:forEach var="item" items="${driverCards}">
            <c:set var="d" value="${item.driver}" />
            <c:set var="f" value="${item.feasibility}" />
            <c:set var="fare" value="${item.fare}" />

            <div class="col-sm-6 col-lg-3 driver-card-col">
                <div class="vehicle-card h-100 d-flex flex-column ${not f.feasible ? 'opacity-75' : ''}">
                    <div class="vehicle-thumb">
                        <img src="${d.thumbnail}" alt="<c:out value='${d.vehicleName}'/>">
                        <c:if test="${d.electric}">
                            <span class="badge-ev"><i class="ri-flashlight-fill me-1"></i>Xe điện -15%</span>
                        </c:if>
                        <c:choose>
                            <c:when test="${f.feasible}">
                                <span class="badge bg-success position-absolute bottom-0 start-0 m-2 rounded-pill">
                                    <i class="ri-checkbox-circle-fill me-1"></i>Sẵn sàng đón
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge bg-danger position-absolute bottom-0 start-0 m-2 rounded-pill">
                                    <i class="ri-time-line me-1"></i>Bận khung giờ này
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="p-3 d-flex flex-column flex-grow-1">
                        <div class="d-flex justify-content-between align-items-center small text-secondary mb-1">
                            <span><i class="ri-map-pin-2-line me-1"></i><c:out value="${d.provinceName}" /></span>
                            <span class="fw-semibold text-dark">
                                <i class="ri-star-fill text-warning me-1"></i>${d.avgRating} (${d.ratingCount})
                            </span>
                        </div>

                        <h6 class="fw-bold mb-1 text-dark"><c:out value="${d.vehicleName}" /></h6>

                        <!-- CHỈ HIỆN 1 TÊN TÀI XẾ, ẨN SĐT, CHE BIỂN SỐ -->
                        <div class="small mb-2 d-flex flex-wrap align-items-center gap-1">
                            <span class="fw-semibold text-success">
                                <i class="ri-user-star-line me-1"></i><c:out value="${d.shortName}" />
                            </span>
                            <c:if test="${d.elite}">
                                <span class="badge bg-success-subtle text-success rounded-pill" style="font-size: 0.68rem;">Ưu tú</span>
                            </c:if>
                            <span class="text-secondary">• ${d.experienceYears} năm KN</span>
                        </div>

                        <!-- CHỈ SỐ CHUYÊN CẦN & BIỂN SỐ CHE -->
                        <div class="d-flex flex-wrap gap-1 mb-2">
                            <span class="spec-chip">${d.seats} chỗ</span>
                            <span class="spec-chip">Biển: <c:out value="${d.maskedPlate}" /></span>
                            <span class="spec-chip ${d.diligenceScore >= 90 ? 'text-success fw-semibold' : 'text-warning-emphasis'}">
                                Chuyên cần: ${d.diligenceScore}%
                            </span>
                        </div>

                        <div class="small mb-3" style="font-size: 0.74rem; line-height: 1.4;">
                            <c:choose>
                                <c:when test="${f.feasible}">
                                    <span class="text-success"><i class="ri-check-line me-1"></i>Khả thi cho lịch ${selectedKm}km (~${f.travelMinutes}p + đệm ${f.bufferMinutes}p)</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-danger"><i class="ri-error-warning-line me-1"></i>Rảnh lại sớm nhất: <strong>${f.nextAvailableFormatted}</strong></span>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center" style="border-color: var(--border-soft) !important;">
                            <div>
                                <div class="text-secondary" style="font-size: 0.7rem;">Tạm tính ${selectedKm}km</div>
                                <span class="price-tag"><fmt:formatNumber value="${fare.subtotalBeforeVoucher}" type="number" groupingUsed="true" />đ</span>
                            </div>
                            <a href="${ctx}/ride/detail?driverId=${d.id}&tripType=${selectedTripType}&distanceKm=${selectedKm}&pickupTime=${selectedTimeISO}"
                               class="btn ${f.feasible ? 'btn-eco' : 'btn-eco-outline'} btn-sm px-3">
                                ${f.feasible ? 'Chọn & Đặt' : 'Xem lịch'}
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>

    <!-- PHÂN TRANG GỌN 12 XE / TRANG -->
    <div id="driverPagination" class="d-flex justify-content-between align-items-center mt-4 pt-3 border-top small d-none" style="border-color: var(--border-soft) !important;">
        <span class="text-secondary" id="driverPageText">Trang 1 / 1</span>
        <div class="d-flex gap-2">
            <button type="button" id="driverPrevBtn" class="btn btn-eco-outline btn-sm py-1 px-3">Trước</button>
            <button type="button" id="driverNextBtn" class="btn btn-eco-outline btn-sm py-1 px-3">Sau</button>
        </div>
    </div>
</main>

<script>
    (function initDriverPagination() {
        const cols = Array.from(document.querySelectorAll('.driver-card-col'));
        if (!cols.length) return;

        const PAGE_SIZE = 12;
        const totalPages = Math.max(1, Math.ceil(cols.length / PAGE_SIZE));
        let page = 1;

        const wrap = document.getElementById('driverPagination');
        const textEl = document.getElementById('driverPageText');
        const prevBtn = document.getElementById('driverPrevBtn');
        const nextBtn = document.getElementById('driverNextBtn');

        function renderPage() {
            const start = (page - 1) * PAGE_SIZE;
            const end = start + PAGE_SIZE;
            cols.forEach((c, idx) => c.classList.toggle('d-none', idx < start || idx >= end));

            if (totalPages > 1) {
                wrap.classList.remove('d-none');
                textEl.textContent = 'Trang ' + page + ' / ' + totalPages;
                prevBtn.disabled = page <= 1;
                nextBtn.disabled = page >= totalPages;
            } else {
                wrap.classList.add('d-none');
            }
        }

        prevBtn.addEventListener('click', () => { if (page > 1) { page--; renderPage(); } });
        nextBtn.addEventListener('click', () => { if (page < totalPages) { page++; renderPage(); } });
        renderPage();
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />