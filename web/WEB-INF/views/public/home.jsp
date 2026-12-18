<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="pageTitle" value="XanhDi - Nền tảng Đặt & Thuê Xe Xanh Toàn Quốc" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container">
    <!-- 1. HERO BẤT ĐỐI XỨNG -->
    <section class="hero-wrapper">
        <div class="row align-items-center g-4 g-lg-5">
            <div class="col-lg-6">
                <div class="eco-pill mb-3">
                    <i class="ri-leaf-line text-success"></i>
                    Ưu tiên xe điện &amp; hành trình xanh 63 tỉnh thành
                </div>
                <h1 class="hero-title mb-3">
                    Chủ động tay lái,<br>
                    <span>di chuyển xanh</span> mọi nơi.
                </h1>
                <p class="text-secondary fs-6 mb-4" style="max-width: 480px; line-height: 1.7;">
                    Thuê xe cá nhân tự lái với thủ tục eKYC gọn nhẹ hoặc đặt xe có tài xế đưa đón sân bay, liên tỉnh với giá cước minh bạch ngay từ đầu.
                </p>

                <div class="d-flex flex-wrap gap-4 pt-2 border-top" style="border-color: var(--border-soft) !important;">
                    <div>
                        <div class="fw-bold fs-4 text-dark">63</div>
                        <div class="small text-secondary">Tỉnh thành phủ sóng</div>
                    </div>
                    <div>
                        <div class="fw-bold fs-4 text-dark">2.400+</div>
                        <div class="small text-secondary">Xe điện &amp; xe đời mới</div>
                    </div>
                    <div>
                        <div class="fw-bold fs-4 text-success">0%</div>
                        <div class="small text-secondary">Phí ẩn khi đặt lịch</div>
                    </div>
                </div>
            </div>

            <div class="col-lg-6">
                <div class="hero-visual">
                    <img src="https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=1000&q=80" alt="Xe điện hiện đại">
                    <div class="hero-floating-stat">
                        <div class="brand-dot" style="width:42px; height:42px;">
                            <i class="ri-flashlight-line fs-5"></i>
                        </div>
                        <div>
                            <div class="fw-bold small text-dark">Giảm 15% khi chọn xe điện</div>
                            <div class="text-secondary" style="font-size: 0.78rem;">Áp dụng toàn quốc • Hỗ trợ trạm sạc</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 2. THANH TÌM KIẾM & ĐẶT XE (2 CHẾ ĐỘ) -->
    <section class="mb-5">
        <div class="booking-dock">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
                <ul class="nav mode-switcher" role="tablist">
                    <li class="nav-item">
                        <button class="nav-link active" data-bs-toggle="pill" data-bs-target="#pane-rental" type="button">
                            <i class="ri-key-2-line me-1"></i> Thuê xe tự lái
                        </button>
                    </li>
                    <li class="nav-item">
                        <button class="nav-link" data-bs-toggle="pill" data-bs-target="#pane-ride" type="button">
                            <i class="ri-taxi-wifi-line me-1"></i> Đặt xe có tài xế
                        </button>
                    </li>
                </ul>
                <span class="small text-secondary"><i class="ri-shield-check-line text-success me-1"></i>Bảo hiểm chuyến đi kèm theo mọi đơn hàng</span>
            </div>

            <div class="tab-content">
                <!-- CHẾ ĐỘ 1: THUÊ XE TỰ LÁI -->
                <div class="tab-pane fade show active" id="pane-rental">
                    <form action="${pageContext.request.contextPath}/cars" method="get" class="row g-3 align-items-end">
                        <div class="col-md-3 eco-input-group">
                            <label>Tỉnh / Thành phố</label>
                            <select name="provinceId" class="form-select" onchange="loadDistricts(this.value, 'homeDistrict')" required>
                                <option value="">Chọn địa điểm nhận xe</option>
                                <c:forEach var="p" items="${provinces}">
                                    <option value="${p.id}"><c:out value="${p.name}" /></option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-2 eco-input-group">
                            <label>Quận / Huyện</label>
                            <select name="districtId" id="homeDistrict" class="form-select">
                                <option value="">Tất cả khu vực</option>
                            </select>
                        </div>
                        <div class="col-md-2 eco-input-group">
                            <label>Nhận xe</label>
                            <input type="datetime-local" id="startDate" name="startDate" class="form-control" required>
                        </div>
                        <div class="col-md-2 eco-input-group">
                            <label>Trả xe</label>
                            <input type="datetime-local" id="endDate" name="endDate" class="form-control" required>
                        </div>
                        <div class="col-md-3">
                            <button type="submit" class="btn btn-eco w-100 py-2" style="height: 46px;">
                                <i class="ri-search-2-line me-1"></i> Tìm xe phù hợp
                            </button>
                        </div>
                    </form>
                </div>

                <!-- CHẾ ĐỘ 2: ĐẶT XE CÓ TÀI XẾ -->
                <div class="tab-pane fade" id="pane-ride">
                    <form action="${pageContext.request.contextPath}/ride/book" method="get" class="row g-3 align-items-end">
                        <div class="col-md-3 eco-input-group">
                            <label>Điểm đón khách</label>
                            <input type="text" name="pickup" class="form-control" placeholder="VD: Sân bay Nội Bài" required>
                        </div>
                        <div class="col-md-3 eco-input-group">
                            <label>Điểm đến</label>
                            <input type="text" name="dropoff" class="form-control" placeholder="VD: TP. Hải Phòng" required>
                        </div>
                        <div class="col-md-2 eco-input-group">
                            <label>Dòng xe</label>
                            <select name="vehicleType" class="form-select">
                                <option value="4_SEAT">4 chỗ (Điện / Xăng)</option>
                                <option value="7_SEAT">7 chỗ gia đình</option>
                                <option value="16_SEAT">16 chỗ du lịch</option>
                            </select>
                        </div>
                        <div class="col-md-2 eco-input-group">
                            <label>Giờ đón</label>
                            <input type="datetime-local" id="ridePickupTime" name="pickupTime" class="form-control" required>
                        </div>
                        <div class="col-md-2">
                            <button type="submit" class="btn btn-eco w-100 py-2" style="height: 46px;">
                                Xem giá ngay
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </section>

    <!-- 3. DANH SÁCH XE NỔI BẬT + LỌC NHANH + XEM TRƯỚC -->
    <section class="mb-5">
        <div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
            <div>
                <h2 class="fw-bold fs-3 mb-1" style="color: var(--eco-dark);">Xe sẵn sàng giao ngay</h2>
                <p class="text-secondary small mb-0">Bấm <strong>Xem nhanh</strong> để kiểm tra thông số &amp; ước tính chi phí trước khi đặt</p>
            </div>
            <div class="d-flex flex-wrap align-items-center gap-2">
                <div class="btn-group btn-group-sm" role="group">
                    <button type="button" class="btn btn-eco filter-btn" data-filter="ALL">Tất cả</button>
                    <button type="button" class="btn btn-eco-outline filter-btn" data-filter="ELECTRIC">
                        <i class="ri-flashlight-fill me-1"></i>Xe điện
                    </button>
                    <button type="button" class="btn btn-eco-outline filter-btn" data-filter="GASOLINE">Xe xăng</button>
                </div>
                <a href="${pageContext.request.contextPath}/cars" class="btn btn-eco-outline btn-sm">
                    Xem toàn bộ <i class="ri-arrow-right-line ms-1"></i>
                </a>
            </div>
        </div>

        <div class="row g-4" id="featuredCarList">
            <c:forEach var="car" items="${featuredCars}">
                <c:set var="rawImg" value="${not empty car.thumbnail ? car.thumbnail : car.imageUrl}" />
                <c:choose>
                    <c:when test="${empty rawImg}">
                        <c:set var="carImgSrc" value="" />
                    </c:when>
                    <c:when test="${fn:startsWith(rawImg, 'http://') || fn:startsWith(rawImg, 'https://')}">
                        <c:set var="carImgSrc" value="${rawImg}" />
                    </c:when>
                    <c:when test="${fn:startsWith(rawImg, '/')}">
                        <c:set var="carImgSrc" value="${rawImg}" />
                    </c:when>
                    <c:otherwise>
                        <c:set var="carImgSrc" value="${pageContext.request.contextPath}/${rawImg}" />
                    </c:otherwise>
                </c:choose>

                <div class="col-sm-6 col-lg-3 car-item" data-fuel="${car.fuelType}">
                    <div class="vehicle-card h-100 d-flex flex-column">
                        <div class="vehicle-thumb">
                            <c:choose>
                                <c:when test="${not empty carImgSrc}">
                                    <img src="${carImgSrc}" alt="<c:out value='${car.name}'/>">
                                </c:when>
                                <c:otherwise>
                                    <div class="d-flex align-items-center justify-content-center h-100 bg-light text-secondary small">
                                        Chưa có ảnh trong CSDL
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <c:if test="${car.fuelType == 'ELECTRIC'}">
                                <span class="badge-ev"><i class="ri-flashlight-fill me-1"></i>Xe điện -15%</span>
                            </c:if>
                        </div>

                        <div class="p-3 d-flex flex-column flex-grow-1">
                            <div class="d-flex justify-content-between align-items-center small text-secondary mb-1">
                                <span><i class="ri-map-pin-2-line me-1"></i><c:out value="${car.provinceName}" /></span>
                                <span class="fw-semibold text-dark"><i class="ri-star-fill text-warning me-1"></i>${car.avgRating}</span>
                            </div>

                            <h6 class="fw-bold mb-2 text-truncate"><c:out value="${car.name}" /></h6>

                            <div class="d-flex flex-wrap gap-1 mb-3">
                                <span class="spec-chip">${car.seats} chỗ</span>
                                <span class="spec-chip">${car.transmission}</span>
                            </div>

                            <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center gap-2" style="border-color: var(--border-soft) !important;">
                                <div>
                                    <span class="price-tag">
                                        <fmt:formatNumber value="${car.pricePerDay}" type="number" groupingUsed="true" />đ
                                    </span>
                                    <span class="small text-secondary">/ngày</span>
                                </div>
                                <div class="d-flex gap-1">
                                    <button type="button"
                                            class="btn btn-eco-outline btn-sm px-2 btn-quick-view"
                                            title="Xem nhanh xe"
                                            data-bs-toggle="modal"
                                            data-bs-target="#carPreviewModal"
                                            data-id="${car.id}"
                                            data-name="<c:out value='${car.name}'/>"
                                            data-province="<c:out value='${car.provinceName}'/>"
                                            data-rating="${car.avgRating}"
                                            data-seats="${car.seats}"
                                            data-transmission="<c:out value='${car.transmission}'/>"
                                            data-fuel="${car.fuelType}"
                                            data-price="${car.pricePerDay}"
                                            data-img="<c:out value='${carImgSrc}'/>">
                                        <i class="ri-eye-line"></i>
                                    </button>
                                    <a href="${pageContext.request.contextPath}/car/detail?id=${car.id}" class="btn btn-eco btn-sm px-3">Chọn xe</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </section>

    <!-- 4. PHÂN TÁCH 2 MÔ HÌNH DỊCH VỤ -->
    <section class="mb-5">
        <div class="row g-4">
            <div class="col-md-6">
                <div class="service-tile">
                    <span class="eco-pill mb-3">Dành cho chủ xe cá nhân</span>
                    <h4 class="fw-bold mb-2" style="color: var(--eco-dark);">Tăng thu nhập từ chiếc xe nhàn rỗi</h4>
                    <p class="text-secondary small mb-4" style="line-height: 1.65;">
                        Chủ động quản lý lịch trống, duyệt khách thuê qua hồ sơ eKYC minh bạch và được bảo vệ bằng biên bản giao nhận điện tử.
                    </p>
                    <a href="${pageContext.request.contextPath}/register?role=OWNER" class="btn btn-eco-outline">Đăng ký cho thuê xe</a>
                </div>
            </div>
            <div class="col-md-6">
                <div class="service-tile dark-tile">
                    <span class="badge bg-success bg-opacity-25 text-white mb-3 px-3 py-2 rounded-pill">Dành cho tài xế đối tác</span>
                    <h4 class="fw-bold mb-2">Nhận cuốc liên tỉnh &amp; sân bay ổn định</h4>
                    <p class="text-light opacity-75 small mb-4" style="line-height: 1.65;">
                        Nguồn khách đặt trước dồi dào trên toàn quốc, chiết khấu thấp và hiển thị lộ trình rõ ràng trước khi bấm nhận chuyến.
                    </p>
                    <a href="${pageContext.request.contextPath}/register?role=DRIVER" class="btn btn-eco">Trở thành tài xế XanhDi</a>
                </div>
            </div>
        </div>
    </section>

    <!-- 5. KHÁCH HÀNG ĐÁNH GIÁ (NẰM GỌN TRONG CONTAINER) -->
    <section class="mb-5">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div class="d-flex flex-wrap align-items-center gap-2">
                <h2 class="fw-bold fs-4 mb-0" style="color: var(--eco-dark);">Khách hàng nói gì về XanhDi</h2>
                <span class="eco-pill py-1 px-2" style="font-size: 0.76rem;">
                    <i class="ri-star-fill text-warning"></i> 4.9/5 (12.800+ chuyến)
                </span>
            </div>
            <span class="small text-secondary">
                <i class="ri-verified-badge-fill text-success me-1"></i>100% đánh giá từ đơn hàng thực
            </span>
        </div>

        <div class="row g-3">
            <div class="col-md-4">
                <div class="review-card h-100 d-flex flex-column">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <div class="text-warning" style="font-size: 0.8rem;">
                            <i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i>
                        </div>
                        <span class="spec-chip" style="font-size: 0.72rem;">Tự lái • VF 8</span>
                    </div>
                    <p class="review-text mb-3 flex-grow-1">
                        "Thủ tục eKYC duyệt trong 5 phút, nhận xe đúng giờ ở Quận 7. Xe điện chạy êm, pin đầy 95% và được giảm 15% rất hời."
                    </p>
                    <div class="d-flex align-items-center gap-2 pt-2 border-top" style="border-color: var(--border-soft) !important;">
                        <div class="review-avatar">M</div>
                        <div class="lh-sm">
                            <div class="fw-semibold text-dark" style="font-size: 0.82rem;">Nguyễn Minh Quân</div>
                            <div class="text-secondary" style="font-size: 0.72rem;">TP. HCM • 2 ngày trước</div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="review-card h-100 d-flex flex-column">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <div class="text-warning" style="font-size: 0.8rem;">
                            <i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i>
                        </div>
                        <span class="spec-chip" style="font-size: 0.72rem;">Có tài xế • Sân bay</span>
                    </div>
                    <p class="review-text mb-3 flex-grow-1">
                        "Đặt xe đón Nội Bài đi Hải Phòng lúc 11h đêm. Tài xế chủ động gọi trước, lái cẩn thận, giá chốt trọn gói không phát sinh."
                    </p>
                    <div class="d-flex align-items-center gap-2 pt-2 border-top" style="border-color: var(--border-soft) !important;">
                        <div class="review-avatar">H</div>
                        <div class="lh-sm">
                            <div class="fw-semibold text-dark" style="font-size: 0.82rem;">Trần Thu Hà</div>
                            <div class="text-secondary" style="font-size: 0.72rem;">Hà Nội • 5 ngày trước</div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="review-card h-100 d-flex flex-column">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <div class="text-warning" style="font-size: 0.8rem;">
                            <i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-fill"></i><i class="ri-star-half-fill"></i>
                        </div>
                        <span class="spec-chip" style="font-size: 0.72rem;">Tự lái • 7 chỗ</span>
                    </div>
                    <p class="review-text mb-3 flex-grow-1">
                        "Thuê xe đi Đà Nẵng - Huế cuối tuần. Biên bản giao nhận điện tử chụp ảnh rõ ràng, cần hỏi trạm sạc có hỗ trợ trả lời ngay."
                    </p>
                    <div class="d-flex align-items-center gap-2 pt-2 border-top" style="border-color: var(--border-soft) !important;">
                        <div class="review-avatar">K</div>
                        <div class="lh-sm">
                            <div class="fw-semibold text-dark" style="font-size: 0.82rem;">Lê Hoàng Khang</div>
                            <div class="text-secondary" style="font-size: 0.72rem;">Đà Nẵng • 1 tuần trước</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>
</main>

<!-- MODAL XEM NHANH XE & TẠM TÍNH GIÁ (BOOTSTRAP 5) -->
<div class="modal fade" id="carPreviewModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 overflow-hidden shadow-lg">
            <div class="row g-0">
                <div class="col-md-6 bg-light position-relative d-flex align-items-center justify-content-center">
                    <img id="pvImg"
                         src=""
                         class="w-100 h-100 object-fit-cover" style="min-height: 320px;" alt="Xem trước xe">
                    <div id="pvNoImg" class="text-secondary small d-none">Chưa có ảnh trong CSDL</div>
                    <span id="pvFuelBadge" class="badge-ev position-absolute top-0 start-0 m-3">
                        <i class="ri-flashlight-fill me-1"></i>Xe điện -15%
                    </span>
                </div>
                <div class="col-md-6 p-4 d-flex flex-column">
                    <div class="d-flex justify-content-between align-items-start mb-2">
                        <div>
                            <div class="small text-secondary mb-1">
                                <i class="ri-map-pin-2-line me-1"></i><span id="pvProvince">TP. Hồ Chí Minh</span>
                                • <i class="ri-star-fill text-warning me-1"></i><strong id="pvRating" class="text-dark">4.9</strong>
                            </div>
                            <h5 class="fw-bold mb-0" id="pvName" style="color: var(--eco-dark);">VinFast VF 8 Plus</h5>
                        </div>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>

                    <div class="row g-2 my-3 text-center">
                        <div class="col-4">
                            <div class="p-2 rounded-3 bg-light">
                                <div class="text-secondary" style="font-size: 0.72rem;">Số chỗ</div>
                                <div class="fw-bold small" id="pvSeats">5 chỗ</div>
                            </div>
                        </div>
                        <div class="col-4">
                            <div class="p-2 rounded-3 bg-light">
                                <div class="text-secondary" style="font-size: 0.72rem;">Hộp số</div>
                                <div class="fw-bold small" id="pvTrans">Tự động</div>
                            </div>
                        </div>
                        <div class="col-4">
                            <div class="p-2 rounded-3 bg-light">
                                <div class="text-secondary" style="font-size: 0.72rem;">Thủ tục</div>
                                <div class="fw-bold small">CCCD + GPLX</div>
                            </div>
                        </div>
                    </div>

                    <!-- Bộ chọn số ngày để tạm tính tiền -->
                    <div class="p-3 rounded-3 mb-3" style="background: #ecfdf5; border: 1px solid #d1fae5;">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <label for="pvDays" class="small fw-semibold text-dark mb-0">Ước tính số ngày thuê:</label>
                            <select id="pvDays" class="form-select form-select-sm w-auto">
                                <option value="1">1 ngày</option>
                                <option value="2">2 ngày</option>
                                <option value="3">3 ngày</option>
                                <option value="5">5 ngày</option>
                                <option value="7">7 ngày</option>
                            </select>
                        </div>
                        <div class="d-flex justify-content-between align-items-baseline">
                            <span class="small text-secondary" id="pvDiscountNote">Đã áp dụng ưu đãi xe điện 15%</span>
                            <strong class="fs-5 text-success" id="pvTotal">1.020.000đ</strong>
                        </div>
                    </div>

                    <div class="mt-auto d-grid gap-2">
                        <a id="pvBookBtn" href="#" class="btn btn-eco py-2">
                            Tiếp tục chọn lịch &amp; đặt xe <i class="ri-arrow-right-line ms-1"></i>
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    // 1. Nạp Quận/Huyện theo Tỉnh/Thành phố (dữ liệu mẫu trước khi nối API Database)
    const districtData = {
        "1": ["Quận 1", "Quận 3", "Quận 7", "TP. Thủ Đức", "Tân Bình (Sân bay TSN)"],
        "2": ["Ba Đình", "Hoàn Kiếm", "Cầu Giấy", "Nam Từ Liêm", "Đông Anh (Nội Bài)"],
        "3": ["Hải Châu", "Sơn Trà", "Ngũ Hành Sơn", "Thanh Khê"],
        "4": ["Ninh Kiều", "Cái Răng", "Bình Thủy"]
    };

    function loadDistricts(provinceId, targetSelectId) {
        const select = document.getElementById(targetSelectId);
        if (!select) return;
        select.innerHTML = '<option value="">Tất cả khu vực</option>';
        const list = districtData[provinceId] || [];
        list.forEach((name, idx) => {
            const opt = document.createElement('option');
            opt.value = idx + 1;
            opt.textContent = name;
            select.appendChild(opt);
        });
    }

    // 2. Chặn chọn ngày quá khứ & tự đồng bộ ngày trả > ngày nhận
    (function initDateLimits() {
        const pad = n => String(n).padStart(2, '0');
        const toISO = d => d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate())
                         + 'T' + pad(d.getHours()) + ':' + pad(d.getMinutes());
        const now = new Date();
        now.setMinutes(0, 0, 0);
        now.setHours(now.getHours() + 2);
        const tomorrow = new Date(now.getTime() + 24 * 60 * 60 * 1000);

        const startEl = document.getElementById('startDate');
        const endEl = document.getElementById('endDate');
        const rideEl = document.getElementById('ridePickupTime');

        if (startEl && endEl) {
            startEl.min = toISO(now);
            startEl.value = toISO(now);
            endEl.min = toISO(tomorrow);
            endEl.value = toISO(tomorrow);

            startEl.addEventListener('change', () => {
                const s = new Date(startEl.value);
                const minEnd = new Date(s.getTime() + 4 * 60 * 60 * 1000);
                endEl.min = toISO(minEnd);
                if (new Date(endEl.value) < minEnd) {
                    endEl.value = toISO(new Date(s.getTime() + 24 * 60 * 60 * 1000));
                }
            });
        }
        if (rideEl) {
            rideEl.min = toISO(now);
            rideEl.value = toISO(now);
        }
    })();

    // 3. Lọc nhanh xe điện / xe xăng trên trang chủ
    document.querySelectorAll('.filter-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.filter-btn').forEach(b => {
                b.classList.remove('btn-eco');
                b.classList.add('btn-eco-outline');
            });
            btn.classList.remove('btn-eco-outline');
            btn.classList.add('btn-eco');

            const filter = btn.dataset.filter;
            document.querySelectorAll('.car-item').forEach(item => {
                item.style.display = (filter === 'ALL' || item.dataset.fuel === filter) ? '' : 'none';
            });
        });
    });

    // 4. Đổ dữ liệu vào Modal Xem nhanh & tự động tính tiền
    let currentPrice = 0;
    let currentIsEV = false;

    function updatePreviewPrice() {
        const days = Number(document.getElementById('pvDays').value) || 1;
        const rawTotal = currentPrice * days;
        const finalTotal = currentIsEV ? Math.round(rawTotal * 0.85) : rawTotal;
        document.getElementById('pvTotal').textContent = finalTotal.toLocaleString('vi-VN') + 'đ';
        document.getElementById('pvDiscountNote').textContent = currentIsEV
            ? 'Đã giảm 15% ưu đãi xe điện'
            : 'Giá niêm yết minh bạch, 0% phí ẩn';
    }

    document.querySelectorAll('.btn-quick-view').forEach(btn => {
        btn.addEventListener('click', () => {
            const d = btn.dataset;
            currentPrice = Number(d.price) || 0;
            currentIsEV = (d.fuel === 'ELECTRIC');

            document.getElementById('pvName').textContent = d.name;
            document.getElementById('pvProvince').textContent = d.province;
            document.getElementById('pvRating').textContent = d.rating;
            document.getElementById('pvSeats').textContent = d.seats + ' chỗ';
            document.getElementById('pvTrans').textContent = d.transmission;

            const pvImg = document.getElementById('pvImg');
            const pvNoImg = document.getElementById('pvNoImg');
            if (d.img) {
                pvImg.src = d.img;
                pvImg.classList.remove('d-none');
                pvNoImg.classList.add('d-none');
            } else {
                pvImg.removeAttribute('src');
                pvImg.classList.add('d-none');
                pvNoImg.classList.remove('d-none');
            }

            const badge = document.getElementById('pvFuelBadge');
            badge.style.display = currentIsEV ? '' : 'none';

            document.getElementById('pvDays').value = '1';
            document.getElementById('pvBookBtn').href = '${pageContext.request.contextPath}/car/detail?id=' + d.id;
            updatePreviewPrice();
        });
    });

    document.getElementById('pvDays').addEventListener('change', updatePreviewPrice);
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />