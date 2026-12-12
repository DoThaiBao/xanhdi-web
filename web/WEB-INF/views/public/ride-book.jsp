<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đặt xe có tài xế - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <!-- TIÊU ĐỀ GỌN -->
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-steering-2-line text-success"></i> Xe có tài xế riêng</span>
            <h1 class="fw-bold h3 mb-1" style="color: var(--eco-dark);">Chọn xe &amp; tài xế cho hành trình của bạn</h1>
            <p class="small text-secondary mb-0">
                Chọn tài xế phù hợp tại khu vực của bạn, sau đó nhập điểm đón và giờ khởi hành ở bước đặt chuyến.
            </p>
        </div>
        <a href="${ctx}/customer/rides" class="btn btn-eco-outline btn-sm px-3">
            <i class="ri-route-line me-1"></i>Chuyến xe của tôi
        </a>
    </div>

    <!-- THANH LỌC GỌN NHẸ -->
    <div class="bg-white border rounded-4 p-3 p-md-4 shadow-sm mb-4" style="border-color: var(--border-soft) !important;">
        <form action="${ctx}/ride/book" method="get" class="row g-3 align-items-end">
            <div class="col-12 col-md-4 col-lg-3 eco-input-group">
                <label>Tỉnh / Thành phố</label>
                <select name="province" class="form-select">
                    <option value="ALL" ${empty selectedProvince ? 'selected' : ''}>Toàn quốc</option>
                    <c:forEach var="p" items="${provinces}">
                        <option value="${p.value}" ${selectedProvince == p.value ? 'selected' : ''}><c:out value="${p.value}" /></option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-6 col-md-4 col-lg-3 eco-input-group">
                <label>Loại chuyến</label>
                <select name="tripType" class="form-select">
                    <option value="ONE_WAY" ${selectedTripType == 'ONE_WAY' ? 'selected' : ''}>Một chiều</option>
                    <option value="ROUND_TRIP" ${selectedTripType == 'ROUND_TRIP' ? 'selected' : ''}>Khứ hồi (-15%)</option>
                    <option value="AIRPORT" ${selectedTripType == 'AIRPORT' ? 'selected' : ''}>Đưa đón sân bay</option>
                </select>
            </div>
            <div class="col-6 col-md-4 col-lg-3 eco-input-group">
                <label>Dòng xe</label>
                <select name="vehicleClass" class="form-select">
                    <option value="ALL" ${selectedVehicleClass == 'ALL' ? 'selected' : ''}>Tất cả dòng xe</option>
                    <option value="EV_5" ${selectedVehicleClass == 'EV_5' ? 'selected' : ''}>Xe điện 5 chỗ</option>
                    <option value="EV_7" ${selectedVehicleClass == 'EV_7' ? 'selected' : ''}>Xe điện 7 chỗ</option>
                    <option value="GAS_5" ${selectedVehicleClass == 'GAS_5' ? 'selected' : ''}>Xe xăng 5 chỗ</option>
                    <option value="GAS_7" ${selectedVehicleClass == 'GAS_7' ? 'selected' : ''}>Xe xăng 7 chỗ</option>
                </select>
            </div>
            <div class="col-12 col-lg-3">
                <button type="submit" class="btn btn-eco w-100" style="height: 46px;">
                    <i class="ri-search-line me-1"></i>Tìm tài xế
                </button>
            </div>
        </form>
    </div>

    <div class="d-flex justify-content-between align-items-center small text-secondary mb-3">
        <span>Hiển thị <strong>${driverCards != null ? driverCards.size() : 0}</strong> tài xế đang hoạt động</span>
        <span class="d-none d-sm-inline">Sắp xếp theo độ chuyên cần &amp; đánh giá</span>
    </div>

    <c:choose>
        <c:when test="${empty driverCards}">
            <div class="bg-white border rounded-4 p-5 text-center shadow-sm" style="border-color: var(--border-soft) !important;">
                <i class="ri-car-line fs-1 text-secondary opacity-50 d-block mb-2"></i>
                <h6 class="fw-bold text-dark mb-1">Chưa tìm thấy tài xế phù hợp</h6>
                <p class="small text-secondary mb-3">Thử chuyển khu vực sang Toàn quốc hoặc chọn tất cả dòng xe.</p>
                <a href="${ctx}/ride/book?province=ALL" class="btn btn-eco btn-sm px-4">Xem tất cả tài xế</a>
            </div>
        </c:when>
        <c:otherwise>
            <!-- DANH SÁCH THẺ XE + TÀI XẾ -->
            <div class="row g-4" id="driverCardsGrid">
                <c:forEach var="item" items="${driverCards}">
                    <c:set var="d" value="${item.driver}" />

                    <div class="col-sm-6 col-lg-4 col-xl-3 driver-card-col">
                        <div class="vehicle-card h-100 d-flex flex-column">
                            <div class="vehicle-thumb">
                                <img src="${d.thumbnail}" alt="<c:out value='${d.vehicleName}'/>">
                                <c:if test="${d.electric}">
                                    <span class="badge-ev"><i class="ri-flashlight-fill me-1"></i>Xe điện -15%</span>
                                </c:if>
                                <span class="badge bg-success position-absolute bottom-0 start-0 m-2 rounded-pill fw-medium">
                                    <i class="ri-checkbox-circle-fill me-1"></i>Đang nhận khách
                                </span>
                            </div>

                            <div class="p-3 d-flex flex-column flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center small text-secondary mb-1">
                                    <span><i class="ri-map-pin-2-line me-1"></i><c:out value="${d.provinceName}" /></span>
                                    <span class="fw-semibold text-dark">
                                        <i class="ri-star-fill text-warning me-1"></i>${d.avgRating}
                                    </span>
                                </div>

                                <h6 class="fw-bold text-dark mb-1 text-truncate"><c:out value="${d.vehicleName}" /></h6>

                                <div class="small text-secondary mb-2">
                                    <span class="fw-semibold text-dark"><c:out value="${d.shortName}" /></span>
                                    <span> • ${d.seats} chỗ • ${d.experienceYears} năm KN</span>
                                </div>

                                <div class="small mb-3 text-success" style="font-size: 0.78rem;">
                                    <i class="ri-shield-check-line me-1"></i>Chuyên cần ${d.diligenceScore}% • Biển <c:out value="${d.maskedPlate}" />
                                </div>

                                <div class="mt-auto pt-3 border-top d-flex justify-content-between align-items-center" style="border-color: var(--border-soft) !important;">
                                    <div class="small text-secondary">
                                        <i class="ri-steering-line me-1"></i>${d.completedTrips} chuyến
                                    </div>
                                    <a href="${ctx}/ride/detail?driverId=${d.id}&tripType=${selectedTripType}"
                                       class="btn btn-eco btn-sm px-3">
                                        Xem &amp; Đặt xe
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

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
            cols.forEach(function (c, idx) { c.classList.toggle('d-none', idx < start || idx >= end); });
            if (totalPages > 1) {
                wrap.classList.remove('d-none');
                textEl.textContent = 'Trang ' + page + ' / ' + totalPages;
                prevBtn.disabled = page <= 1;
                nextBtn.disabled = page >= totalPages;
            } else {
                wrap.classList.add('d-none');
            }
        }

        prevBtn.addEventListener('click', function () { if (page > 1) { page--; renderPage(); } });
        nextBtn.addEventListener('click', function () { if (page < totalPages) { page++; renderPage(); } });
        renderPage();
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />