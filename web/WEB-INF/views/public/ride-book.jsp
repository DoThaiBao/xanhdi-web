<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
                Kiểm tra lịch trống trực tiếp theo thời gian đón. Thông tin liên hệ đầy đủ sẽ hiển thị sau khi đặt chuyến.
            </p>
        </div>
        <a href="${ctx}/customer/rides" class="btn btn-eco-outline btn-sm px-3">
            <i class="ri-route-line me-1"></i>Chuyến xe của tôi
        </a>
    </div>

    <!-- THANH LỌC HÀNH TRÌNH ĐỒNG BỘ -->
    <div class="bg-white border rounded-4 p-3 p-md-4 shadow-sm mb-4" style="border-color: var(--border-soft) !important;">
        <form action="${ctx}/ride/book" method="get" class="row g-3 align-items-end">
            <div class="col-6 col-lg-2 eco-input-group">
                <label>Tỉnh / Thành phố</label>
                <select name="province" class="form-select">
                    <option value="">Toàn quốc</option>
                    <c:forEach var="p" items="${provinces}">
                        <option value="${p.value}" ${selectedProvince == p.value ? 'selected' : ''}><c:out value="${p.value}" /></option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-6 col-lg-2 eco-input-group">
                <label>Loại chuyến</label>
                <select name="tripType" class="form-select">
                    <option value="ONE_WAY" ${selectedTripType == 'ONE_WAY' ? 'selected' : ''}>Một chiều</option>
                    <option value="ROUND_TRIP" ${selectedTripType == 'ROUND_TRIP' ? 'selected' : ''}>Khứ hồi (-15%)</option>
                    <option value="AIRPORT" ${selectedTripType == 'AIRPORT' ? 'selected' : ''}>Đưa đón sân bay</option>
                </select>
            </div>
            <div class="col-6 col-lg-2 eco-input-group">
                <label>Dòng xe</label>
                <select name="vehicleClass" class="form-select">
                    <option value="ALL" ${selectedVehicleClass == 'ALL' ? 'selected' : ''}>Tất cả dòng xe</option>
                    <option value="EV_5" ${selectedVehicleClass == 'EV_5' ? 'selected' : ''}>Xe điện 5 chỗ</option>
                    <option value="EV_7" ${selectedVehicleClass == 'EV_7' ? 'selected' : ''}>Xe điện 7 chỗ</option>
                    <option value="GAS_5" ${selectedVehicleClass == 'GAS_5' ? 'selected' : ''}>Xe xăng 5 chỗ</option>
                    <option value="GAS_7" ${selectedVehicleClass == 'GAS_7' ? 'selected' : ''}>Xe xăng 7 chỗ</option>
                </select>
            </div>
            <div class="col-6 col-lg-2 eco-input-group">
                <label>Quãng đường (km)</label>
                <input type="number" name="distanceKm" class="form-control" value="${selectedKm}" min="2" max="500">
            </div>
            <div class="col-md-8 col-lg-2 eco-input-group">
                <label>Giờ đón dự kiến</label>
                <input type="datetime-local" name="pickupTime" class="form-control" value="${selectedTimeISO}">
            </div>
            <div class="col-md-4 col-lg-2">
                <button type="submit" class="btn btn-eco w-100" style="height: 46px;">
                    <i class="ri-search-line me-1"></i>Tìm xe trống
                </button>
            </div>
        </form>
    </div>

    <div class="d-flex justify-content-between align-items-center small text-secondary mb-3">
        <span>Hiển thị <strong>${driverCards != null ? driverCards.size() : 0}</strong> tài xế phù hợp</span>
        <span class="d-none d-sm-inline">Sắp xếp theo lịch sẵn sàng &amp; đánh giá</span>
    </div>

    <!-- DANH SÁCH THẺ XE + TÀI XẾ THOÁNG MẮT -->
    <div class="row g-4" id="driverCardsGrid">
        <c:forEach var="item" items="${driverCards}">
            <c:set var="d" value="${item.driver}" />
            <c:set var="f" value="${item.feasibility}" />
            <c:set var="fare" value="${item.fare}" />

            <div class="col-sm-6 col-lg-4 col-xl-3 driver-card-col">
                <div class="vehicle-card h-100 d-flex flex-column ${not f.feasible ? 'opacity-75' : ''}">
                    <div class="vehicle-thumb">
                        <img src="${d.thumbnail}" alt="<c:out value='${d.vehicleName}'/>">
                        <c:if test="${d.electric}">
                            <span class="badge-ev"><i class="ri-flashlight-fill me-1"></i>Xe điện -15%</span>
                        </c:if>
                        <span class="badge ${f.feasible ? 'bg-success' : 'bg-secondary'} position-absolute bottom-0 start-0 m-2 rounded-pill fw-medium">
                            <i class="${f.feasible ? 'ri-checkbox-circle-fill' : 'ri-time-line'} me-1"></i>${f.feasible ? 'Sẵn sàng đón' : 'Đang bận'}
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

                        <div class="small mb-3" style="font-size: 0.78rem;">
                            <c:choose>
                                <c:when test="${f.feasible}">
                                    <span class="text-success"><i class="ri-shield-check-line me-1"></i>Chuyên cần ${d.diligenceScore}% • Biển <c:out value="${d.maskedPlate}" /></span>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-danger"><i class="ri-time-line me-1"></i>Rảnh từ <strong>${f.nextAvailableFormatted}</strong></span>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="mt-auto pt-3 border-top d-flex justify-content-between align-items-center" style="border-color: var(--border-soft) !important;">
                            <div>
                                <div class="text-secondary" style="font-size: 0.72rem;">Ước tính ${selectedKm}km</div>
                                <span class="price-tag"><fmt:formatNumber value="${fare.subtotalBeforeVoucher}" type="number" groupingUsed="true" />đ</span>
                            </div>
                            <a href="${ctx}/ride/detail?driverId=${d.id}&tripType=${selectedTripType}&distanceKm=${selectedKm}&pickupTime=${selectedTimeISO}"
                               class="btn ${f.feasible ? 'btn-eco' : 'btn-eco-outline'} btn-sm px-3">
                                ${f.feasible ? 'Đặt xe' : 'Xem lịch'}
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>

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