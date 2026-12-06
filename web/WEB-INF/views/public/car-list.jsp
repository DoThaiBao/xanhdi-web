<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Danh sách xe tự lái - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-key-2-line text-success"></i> Thuê xe tự lái toàn quốc</span>
            <h1 class="fw-bold fs-3 mb-0" style="color: var(--eco-dark);">Chọn chiếc xe phù hợp với bạn</h1>
        </div>
        <a href="${ctx}/customer/rentals" class="btn btn-eco-outline btn-sm">
            <i class="ri-file-list-3-line me-1"></i>Đơn thuê &amp; Hóa đơn của tôi
        </a>
    </div>

    <div class="booking-dock mb-4">
        <form action="${ctx}/cars" method="get" class="row g-3 align-items-end">
            <div class="col-md-4 eco-input-group">
                <label>Tỉnh / Thành phố</label>
                <select name="provinceId" class="form-select">
                    <option value="">Tất cả khu vực</option>
                    <c:forEach var="p" items="${provinces}">
                        <option value="${p.key}" ${selectedProvinceId == p.key.toString() ? 'selected' : ''}><c:out value="${p.value}" /></option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-md-3 eco-input-group">
                <label>Nhiên liệu</label>
                <select name="fuel" class="form-select">
                    <option value="ALL" ${selectedFuel == 'ALL' ? 'selected' : ''}>Tất cả (Điện &amp; Xăng)</option>
                    <option value="ELECTRIC" ${selectedFuel == 'ELECTRIC' ? 'selected' : ''}>Xe điện EV (-15%)</option>
                    <option value="GASOLINE" ${selectedFuel == 'GASOLINE' ? 'selected' : ''}>Xe xăng</option>
                </select>
            </div>
            <div class="col-md-2 eco-input-group">
                <label>Số chỗ</label>
                <select name="seats" class="form-select">
                    <option value="">Tất cả</option>
                    <option value="4" ${selectedSeats == '4' ? 'selected' : ''}>4 chỗ</option>
                    <option value="5" ${selectedSeats == '5' ? 'selected' : ''}>5 chỗ</option>
                    <option value="7" ${selectedSeats == '7' ? 'selected' : ''}>7 chỗ</option>
                </select>
            </div>
            <div class="col-md-3">
                <button type="submit" class="btn btn-eco w-100" style="height: 46px;">
                    <i class="ri-filter-3-line me-1"></i>Lọc xe
                </button>
            </div>
        </form>
    </div>

    <div class="row g-4">
        <c:forEach var="car" items="${cars}">
            <div class="col-sm-6 col-lg-3">
                <div class="vehicle-card h-100 d-flex flex-column">
                    <div class="vehicle-thumb">
                        <img src="${car.thumbnail}" alt="<c:out value='${car.name}'/>">
                        <c:if test="${car.fuelType == 'ELECTRIC'}">
                            <span class="badge-ev"><i class="ri-flashlight-fill me-1"></i>Xe điện -15%</span>
                        </c:if>
                    </div>
                    <div class="p-3 d-flex flex-column flex-grow-1">
                        <div class="d-flex justify-content-between small text-secondary mb-1">
                            <span><i class="ri-map-pin-2-line me-1"></i><c:out value="${car.provinceName}" /></span>
                            <span class="fw-semibold text-dark"><i class="ri-star-fill text-warning me-1"></i>${car.avgRating} (${car.tripCount})</span>
                        </div>
                        <h6 class="fw-bold mb-1"><c:out value="${car.name}" /></h6>
                        <div class="small text-secondary mb-2">Biển số: <strong><c:out value="${car.licensePlate}" /></strong> • Pin/Xăng giao: <strong>${car.batteryOrFuelPercent}%</strong></div>
                        <div class="d-flex gap-1 mb-3">
                            <span class="spec-chip">${car.seats} chỗ</span>
                            <span class="spec-chip">${car.transmission}</span>
                        </div>
                        <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center" style="border-color: var(--border-soft) !important;">
                            <div>
                                <span class="price-tag"><fmt:formatNumber value="${car.pricePerDay}" type="number" groupingUsed="true" />đ</span>
                                <span class="small text-secondary">/ngày</span>
                            </div>
                            <a href="${ctx}/car/detail?id=${car.id}" class="btn btn-eco btn-sm px-3">Chi tiết &amp; Đặt</a>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />