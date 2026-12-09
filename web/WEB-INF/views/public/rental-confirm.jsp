<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Chọn hình thức giao nhận xe - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="mb-4">
        <a href="${ctx}/car/detail?id=${car.id}" class="small text-secondary text-decoration-none d-inline-block mb-2">
            <i class="ri-arrow-left-line me-1"></i>Quay lại chọn lại thời gian thuê
        </a>
        <div>
            <span class="eco-pill mb-2"><i class="ri-map-pin-2-line text-success"></i> Bước 2 • Hình thức giao nhận xe</span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Chọn tự tới lấy xe hay giao xe tận nơi</h1>
        </div>
    </div>

    <c:if test="${not empty confirmError}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3 d-flex align-items-center gap-2">
            <i class="ri-error-warning-fill fs-5"></i>
            <span><c:out value="${confirmError}" /></span>
        </div>
    </c:if>

    <form action="${ctx}/rental/book" method="post" id="confirmDeliveryForm"
          data-loading-text="Đang xác thực quãng đường &amp; tạo thông tin đơn thuê...">
        <input type="hidden" name="carId" value="${car.id}">
        <input type="hidden" name="startDate" value="${startDateRaw}">
        <input type="hidden" name="endDate" value="${endDateRaw}">
        <input type="hidden" name="paymentPlan" value="${paymentPlan}">
        <input type="hidden" name="includeInsurance" value="${includeInsurance ? '1' : '0'}">
        <input type="hidden" name="deliveryLat" id="deliveryLatInput" value="">
        <input type="hidden" name="deliveryLng" id="deliveryLngInput" value="">

        <div class="row g-4">
            <!-- CỘT TRÁI: CHỌN HÌNH THỨC GIAO NHẬN & BẢN ĐỒ TÍNH KM TỰ ĐỘNG -->
            <div class="col-lg-7 d-flex flex-column gap-4">
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold mb-3" style="color: var(--eco-dark);">
                        <i class="ri-car-line text-success me-2"></i>1. Chọn hình thức nhận xe
                    </h5>

                    <!-- Địa chỉ gốc của chủ xe -->
                    <div class="p-3 rounded-3 mb-3 small" style="background: #F8FAFC; border: 1px solid #E2E8F0;">
                        <div class="text-secondary mb-1"><i class="ri-home-4-line text-success me-1"></i><strong>Địa chỉ xe của chủ xe (Điểm xuất phát):</strong></div>
                        <div class="fw-bold text-dark"><c:out value="${ownerAddress}" /> • Chủ xe: <c:out value="${car.ownerName}" /></div>
                    </div>

                    <div class="d-grid gap-3">
                        <label id="lblSelfPickup"
                               class="p-3 rounded-3 border d-flex justify-content-between align-items-start gap-3"
                               style="cursor: pointer;">
                            <div class="d-flex align-items-start gap-3">
                                <input class="form-check-input mt-1" type="radio" name="deliveryMode" value="SELF_PICKUP" checked>
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-store-2-line text-success me-1"></i>Khách tự tới lấy xe tại địa chỉ chủ xe
                                    </div>
                                    <div class="small text-secondary mt-1">
                                        Nhận xe tại <strong><c:out value="${ownerAddress}" /></strong>. Không phát sinh phí giao xe.
                                    </div>
                                </div>
                            </div>
                            <span class="badge bg-success-subtle text-success rounded-pill">0đ</span>
                        </label>

                        <label id="lblHomeDelivery"
                               class="p-3 rounded-3 border d-flex justify-content-between align-items-start gap-3"
                               style="cursor: pointer;">
                            <div class="d-flex align-items-start gap-3">
                                <input class="form-check-input mt-1" type="radio" name="deliveryMode" value="HOME_DELIVERY">
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-truck-line text-primary me-1"></i>Giao xe tận nơi theo địa chỉ khách nhập
                                    </div>
                                    <div class="small text-secondary mt-1">
                                        Hệ thống tự đo quãng đường bằng <strong>Bản đồ Map API</strong>. Miễn phí <strong>5 km đầu</strong>, từ km thứ 6 tính <strong>15.000đ/km</strong>.
                                    </div>
                                </div>
                            </div>
                            <span class="badge bg-primary-subtle text-primary rounded-pill">Đo bằng Map</span>
                        </label>
                    </div>

                    <!-- Khối nhập địa chỉ & bản đồ tính km tự động (chỉ hiện khi chọn HOME_DELIVERY) -->
                    <div id="deliveryDetailBox" class="mt-4 p-3 rounded-3 border d-none" style="background: #F8FAFC; border-color: #CBD5E1 !important;">
                        <h6 class="fw-bold mb-2" style="color: var(--eco-dark);">
                            <i class="ri-map-pin-user-line text-primary me-1"></i>2. Nhập địa chỉ giao xe của bạn
                        </h6>
                        <p class="small text-secondary mb-3">
                            Nhập địa chỉ cụ thể rồi bấm <strong>Tính quãng đường</strong> (hoặc bấm trực tiếp lên bản đồ để ghim vị trí nhận xe). Quãng đường được tính tự động chống sai lệch.
                        </p>

                        <div class="input-group mb-2">
                            <input type="text" name="deliveryAddress" id="deliveryAddressInput" class="form-control"
                                   placeholder="VD: Bến xe Mỹ Đình, Nam Từ Liêm, Hà Nội...">
                            <button type="button" id="calcRouteBtn" class="btn btn-eco">
                                <i class="ri-route-line me-1"></i>Tính quãng đường
                            </button>
                        </div>

                        <div id="mapStatusMsg" class="small mb-3 text-secondary">
                            Chưa tính quãng đường. Vui lòng nhập địa chỉ và bấm "Tính quãng đường".
                        </div>

                        <!-- Bản đồ Leaflet -->
                        <div id="deliveryMap" class="rounded-3 border mb-3" style="height: 280px; width: 100%; z-index: 1;"></div>

                        <!-- Kết quả quãng đường chỉ đọc (không cho khách sửa km) -->
                        <div id="routeResultBox" class="p-3 rounded-3 small d-none" style="background: #EFF6FF; border: 1px dashed #3B82F6;">
                            <div class="d-flex justify-content-between align-items-center mb-1">
                                <span class="text-secondary">Quãng đường đo từ bản đồ:</span>
                                <strong id="kmMeasuredText" class="text-dark">0 km</strong>
                            </div>
                            <div class="d-flex justify-content-between align-items-center">
                                <span id="kmFormulaText" class="text-primary-emphasis">Miễn phí 5 km đầu</span>
                                <strong id="kmFeePreview" class="text-primary fs-6">0đ</strong>
                            </div>
                        </div>
                    </div>

                    <div id="selfPickupNoteBox" class="mt-4 p-3 rounded-3 small" style="background: #F4FBF7; border: 1px dashed var(--eco-primary);">
                        <i class="ri-checkbox-circle-line text-success me-1"></i>
                        Bạn đang chọn <strong>tự tới lấy xe</strong> tại địa chỉ của chủ xe (<c:out value="${ownerAddress}" />). Phí giao xe: <strong>0đ</strong>.
                    </div>
                </div>
            </div>

            <!-- CỘT PHẢI: TÓM TẮT ĐƠN & TỔNG TIỀN -->
            <div class="col-lg-5">
                <div class="bg-white border rounded-4 p-4 shadow-sm sticky-top" style="top: 88px; border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold pb-3 mb-3 border-bottom" style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                        Tóm tắt đơn thuê xe
                    </h5>

                    <div class="d-flex gap-3 mb-3 pb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                        <img src="${car.thumbnail}" class="rounded-3 object-fit-cover" style="width: 82px; height: 64px;" alt="${car.name}">
                        <div class="small">
                            <div class="fw-bold text-dark"><c:out value="${car.name}" /></div>
                            <div class="text-secondary"><c:out value="${car.licensePlate}" /> • ${days} ngày</div>
                            <div class="text-secondary" style="font-size: 0.76rem;">
                                ${startDateDisplay} &rarr; ${endDateDisplay}
                            </div>
                        </div>
                    </div>

                    <div class="d-grid gap-2 small mb-3">
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Giá thuê (${days} ngày):</span>
                            <strong><fmt:formatNumber value="${baseAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between text-success">
                            <span>Ưu đãi xe điện EV:</span>
                            <strong>-<fmt:formatNumber value="${discountAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Bảo hiểm chuyến đi:</span>
                            <strong><fmt:formatNumber value="${insuranceAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Phí giao xe tận nơi:</span>
                            <strong id="summaryDeliveryFee" class="text-primary">0đ</strong>
                        </div>
                    </div>

                    <div class="p-3 rounded-3 mb-3" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                        <div class="d-flex justify-content-between small mb-1">
                            <span>Tổng cộng đơn thuê:</span>
                            <strong id="summaryGrandTotal"><fmt:formatNumber value="${subtotalWithoutDelivery}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between align-items-baseline pt-2 border-top" style="border-color: #b7e6d1 !important;">
                            <span class="fw-bold text-dark">
                                <c:choose>
                                    <c:when test="${paymentPlan == 'FULL'}">Thanh toán ngay (100%):</c:when>
                                    <c:when test="${paymentPlan == 'DEPOSIT'}">Đặt cọc ngay (30%):</c:when>
                                    <c:otherwise>Thanh toán khi nhận xe:</c:otherwise>
                                </c:choose>
                            </span>
                            <strong class="fs-4 text-success" id="summaryPayNow">0đ</strong>
                        </div>
                    </div>

                    <button type="submit" id="confirmNextBtn" class="btn btn-eco w-100 py-2" style="height: 48px;">
                        <c:choose>
                            <c:when test="${paymentPlan == 'AT_PICKUP'}">
                                Xác nhận đặt xe &amp; Xuất phiếu <i class="ri-arrow-right-line ms-1"></i>
                            </c:when>
                            <c:otherwise>
                                Xác nhận &amp; Sang trang thanh toán <i class="ri-arrow-right-line ms-1"></i>
                            </c:otherwise>
                        </c:choose>
                    </button>
                </div>
            </div>
        </div>
    </form>
</main>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
(function () {
    const subtotalBase = Number("${subtotalWithoutDelivery}") || 0;
    const paymentPlan = "${paymentPlan}";
    const ownerAddress = "<c:out value='${ownerAddress}' />";
    const ownerProvince = "<c:out value='${car.provinceName}' />";

    const lblSelf = document.getElementById("lblSelfPickup");
    const lblHome = document.getElementById("lblHomeDelivery");
    const detailBox = document.getElementById("deliveryDetailBox");
    const selfNoteBox = document.getElementById("selfPickupNoteBox");
    const addrInput = document.getElementById("deliveryAddressInput");
    const latInput = document.getElementById("deliveryLatInput");
    const lngInput = document.getElementById("deliveryLngInput");
    const calcRouteBtn = document.getElementById("calcRouteBtn");
    const mapStatusMsg = document.getElementById("mapStatusMsg");
    const routeResultBox = document.getElementById("routeResultBox");
    const kmMeasuredText = document.getElementById("kmMeasuredText");
    const kmFormulaText = document.getElementById("kmFormulaText");
    const kmFeePreview = document.getElementById("kmFeePreview");
    const summaryDeliveryFee = document.getElementById("summaryDeliveryFee");
    const summaryGrandTotal = document.getElementById("summaryGrandTotal");
    const summaryPayNow = document.getElementById("summaryPayNow");
    const confirmNextBtn = document.getElementById("confirmNextBtn");

    let map = null;
    let ownerCoord = null;
    let ownerMarker = null;
    let customerMarker = null;
    let routeLayer = null;
    let calculatedKm = 0;
    let routeReady = false;

    function fmt(n) {
        return Math.max(0, Math.round(n)).toLocaleString("vi-VN") + "đ";
    }

    function getMode() {
        const checked = document.querySelector('input[name="deliveryMode"]:checked');
        return checked ? checked.value : "SELF_PICKUP";
    }

    function updateTotals() {
        const isHome = getMode() === "HOME_DELIVERY";
        let deliveryFee = 0;

        if (isHome && routeReady && calculatedKm > 0) {
            const billKm = Math.ceil(calculatedKm);
            const extraKm = Math.max(0, billKm - 5);
            deliveryFee = extraKm * 15000;

            kmMeasuredText.textContent = calculatedKm.toFixed(1) + " km (làm tròn " + billKm + " km)";
            kmFormulaText.textContent = extraKm === 0
                ? "Trong phạm vi miễn phí 5 km đầu"
                : "Miễn phí 5 km đầu, tính phí " + extraKm + " km × 15.000đ";
            kmFeePreview.textContent = deliveryFee > 0 ? ("+" + fmt(deliveryFee)) : "0đ";
            routeResultBox.classList.remove("d-none");
        } else {
            routeResultBox.classList.add("d-none");
        }

        const grandTotal = subtotalBase + deliveryFee;
        const payNow = paymentPlan === "DEPOSIT" ? Math.round(grandTotal * 0.30) : grandTotal;

        summaryDeliveryFee.textContent = deliveryFee > 0 ? ("+" + fmt(deliveryFee)) : "0đ";
        summaryGrandTotal.textContent = fmt(grandTotal);
        summaryPayNow.textContent = fmt(payNow);

        // Chống bỏ qua tính km: nếu chọn giao tận nơi mà chưa có tuyến đường hợp lệ -> khóa nút tiếp tục
        confirmNextBtn.disabled = isHome && !routeReady;
    }

    async function geocodeVN(query) {
        const url = "https://nominatim.openstreetmap.org/search?format=json&limit=1&countrycodes=vn&q=" + encodeURIComponent(query);
        const res = await fetch(url, { headers: { "Accept-Language": "vi" } });
        const data = await res.json();
        if (!Array.isArray(data) || data.length === 0) return null;
        return { lat: parseFloat(data[0].lat), lon: parseFloat(data[0].lon), display: data[0].display_name };
    }

    async function reverseGeocodeVN(lat, lon) {
        try {
            const url = "https://nominatim.openstreetmap.org/reverse?format=json&lat=" + lat + "&lon=" + lon;
            const res = await fetch(url, { headers: { "Accept-Language": "vi" } });
            const data = await res.json();
            return data && data.display_name ? data.display_name : (lat.toFixed(5) + ", " + lon.toFixed(5));
        } catch (e) {
            return lat.toFixed(5) + ", " + lon.toFixed(5);
        }
    }

    async function initMapIfNeeded() {
        if (!map) {
            map = L.map("deliveryMap").setView([16.0471, 108.2068], 6);
            L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
                maxZoom: 19,
                attribution: "&copy; OpenStreetMap"
            }).addTo(map);

            map.on("click", async function (ev) {
                const { lat, lng } = ev.latlng;
                mapStatusMsg.innerHTML = '<span class="text-primary">Đang lấy địa chỉ &amp; đo quãng đường từ vị trí vừa chọn...</span>';
                const addrName = await reverseGeocodeVN(lat, lng);
                addrInput.value = addrName;
                await drawRouteToCoord(lat, lng);
            });
        }

        setTimeout(() => map.invalidateSize(), 150);

        if (!ownerCoord) {
            mapStatusMsg.textContent = "Đang định vị địa chỉ xe của chủ xe trên bản đồ...";
            ownerCoord = await geocodeVN(ownerAddress + ", Việt Nam");
            if (ownerCoord) {
                map.setView([ownerCoord.lat, ownerCoord.lon], 13);
                ownerMarker = L.marker([ownerCoord.lat, ownerCoord.lon]).addTo(map)
                    .bindPopup("<strong>Vị trí xe chủ xe</strong><br>" + ownerAddress)
                    .openPopup();
                mapStatusMsg.textContent = "Đã định vị xe chủ xe. Hãy nhập địa chỉ giao xe hoặc bấm lên bản đồ để tính km.";
            } else {
                mapStatusMsg.innerHTML = '<span class="text-danger">Không định vị được địa chỉ chủ xe. Vui lòng thử lại sau.</span>';
            }
        }
    }

    async function drawRouteToCoord(destLat, destLon) {
        if (!ownerCoord) {
            await initMapIfNeeded();
            if (!ownerCoord) return;
        }

        routeReady = false;
        calculatedKm = 0;
        latInput.value = destLat.toFixed(6);
        lngInput.value = destLon.toFixed(6);
        updateTotals();

        if (customerMarker) map.removeLayer(customerMarker);
        customerMarker = L.marker([destLat, destLon]).addTo(map)
            .bindPopup("<strong>Điểm giao xe cho bạn</strong>")
            .openPopup();

        if (routeLayer) {
            map.removeLayer(routeLayer);
            routeLayer = null;
        }

        try {
            const osrmUrl = "https://router.project-osrm.org/route/v1/driving/"
                + ownerCoord.lon + "," + ownerCoord.lat + ";"
                + destLon + "," + destLat + "?overview=full&geometries=geojson";
            const res = await fetch(osrmUrl);
            const data = await res.json();

            if (!data.routes || data.routes.length === 0) {
                mapStatusMsg.innerHTML = '<span class="text-danger">Không tìm thấy đường ô tô tới vị trí này. Vui lòng chọn địa chỉ khác.</span>';
                return;
            }

            const route = data.routes[0];
            calculatedKm = route.distance / 1000.0;

            if (calculatedKm > 150) {
                mapStatusMsg.innerHTML = '<span class="text-danger">Khoảng cách ' + calculatedKm.toFixed(1) + ' km vượt quá giới hạn giao xe tối đa 150 km.</span>';
                return;
            }

            routeLayer = L.geoJSON(route.geometry, {
                style: { color: "#059669", weight: 5, opacity: 0.85 }
            }).addTo(map);
            map.fitBounds(routeLayer.getBounds(), { padding: [30, 30] });

            routeReady = true;
            mapStatusMsg.innerHTML = '<span class="text-success fw-semibold"><i class="ri-checkbox-circle-fill me-1"></i>Đã tính xong quãng đường thực tế từ địa chỉ chủ xe (' + calculatedKm.toFixed(1) + ' km).</span>';
            updateTotals();
        } catch (err) {
            mapStatusMsg.innerHTML = '<span class="text-danger">Lỗi gọi API bản đồ OSRM. Vui lòng bấm Tính quãng đường lại.</span>';
        }
    }

    async function handleCalcByAddress() {
        const raw = (addrInput.value || "").trim();
        if (!raw) {
            mapStatusMsg.innerHTML = '<span class="text-danger">Vui lòng nhập địa chỉ giao xe trước khi tính quãng đường.</span>';
            return;
        }
        calcRouteBtn.disabled = true;
        mapStatusMsg.innerHTML = '<span class="text-primary">Đang tìm tọa độ địa chỉ và tính quãng đường...</span>';
        try {
            const query = raw.toLowerCase().includes("việt nam") ? raw : (raw + ", " + ownerProvince + ", Việt Nam");
            let dest = await geocodeVN(query);
            if (!dest) dest = await geocodeVN(raw + ", Việt Nam");

            if (!dest) {
                mapStatusMsg.innerHTML = '<span class="text-danger">Không tìm thấy địa chỉ này. Hãy ghi rõ tên đường, phường/quận hoặc bấm trực tiếp lên bản đồ.</span>';
                return;
            }
            await drawRouteToCoord(dest.lat, dest.lon);
        } finally {
            calcRouteBtn.disabled = false;
        }
    }

    function handleModeChange() {
        const isHome = getMode() === "HOME_DELIVERY";
        lblSelf.style.borderColor = !isHome ? "var(--eco-primary)" : "var(--border-soft)";
        lblSelf.style.background = !isHome ? "#F4FBF7" : "#FFFFFF";
        lblHome.style.borderColor = isHome ? "var(--eco-primary)" : "var(--border-soft)";
        lblHome.style.background = isHome ? "#F0F9FF" : "#FFFFFF";

        detailBox.classList.toggle("d-none", !isHome);
        selfNoteBox.classList.toggle("d-none", isHome);
        addrInput.required = isHome;

        if (isHome) {
            initMapIfNeeded();
        }
        updateTotals();
    }

    document.querySelectorAll('input[name="deliveryMode"]').forEach(r => r.addEventListener("change", handleModeChange));
    calcRouteBtn.addEventListener("click", handleCalcByAddress);
    addrInput.addEventListener("input", () => {
        if (getMode() === "HOME_DELIVERY") {
            routeReady = false;
            latInput.value = "";
            lngInput.value = "";
            updateTotals();
        }
    });

    handleModeChange();
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />