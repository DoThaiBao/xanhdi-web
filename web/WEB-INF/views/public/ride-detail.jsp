<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đặt xe cùng ${driver.shortName} - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="mb-4 d-flex flex-wrap justify-content-between align-items-center gap-2">
        <div>
            <a href="${ctx}/ride/book" class="text-decoration-none small text-secondary d-inline-flex align-items-center gap-1 mb-1">
                <i class="ri-arrow-left-line"></i>Quay lại danh sách tài xế
            </a>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Xác nhận lịch trình &amp; Thanh toán</h1>
        </div>
        <span class="eco-pill"><i class="ri-shield-check-line text-success"></i> Bảo vệ giao dịch XanhDi</span>
    </div>

    <c:if test="${not empty rideError}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4 d-flex align-items-center gap-2">
            <i class="ri-error-warning-fill fs-5"></i>
            <span><c:out value="${rideError}" /></span>
        </div>
    </c:if>

    <form action="${ctx}/ride/detail" method="post" id="rideBookingForm"
          data-confirm-title="Xác nhận đặt xe có tài xế"
          data-confirm-msg="Bạn có chắc chắn muốn xác nhận đặt chuyến xe này không?"
          data-confirm-btn="Xác nhận đặt chuyến"
          data-loading-text="Đang tạo chuyến xe...">
        <input type="hidden" name="driverId" value="${driver.id}">

        <div class="row g-4">
            <!-- CỘT TRÁI -->
            <div class="col-lg-7 d-flex flex-column gap-4">

                <!-- 1. THÔNG TIN XE & TÀI XẾ -->
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <div class="d-flex flex-column flex-sm-row gap-3 align-items-sm-center">
                        <img src="${driver.thumbnail}" alt="<c:out value='${driver.vehicleName}'/>"
                             class="rounded-3 object-fit-cover" style="width: 120px; height: 84px;">
                        <div class="flex-grow-1">
                            <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                                <h5 class="fw-bold mb-0 text-dark"><c:out value="${driver.vehicleName}" /></h5>
                                <c:if test="${driver.electric}">
                                    <span class="badge bg-success-subtle text-success rounded-pill small">Xe điện -15%</span>
                                </c:if>
                            </div>
                            <div class="small text-secondary mb-2">
                                Tài xế <strong class="text-dark"><c:out value="${driver.shortName}" /></strong>
                                • ${driver.seats} chỗ • Biển <c:out value="${driver.maskedPlate}" /> • <c:out value="${driver.provinceName}" />
                            </div>
                            <div class="d-flex flex-wrap gap-3 small">
                                <span><i class="ri-star-fill text-warning me-1"></i><strong>${driver.avgRating}</strong> (${driver.ratingCount} đánh giá)</span>
                                <span class="text-success"><i class="ri-shield-check-line me-1"></i>Chuyên cần ${driver.diligenceScore}%</span>
                                <span class="text-secondary"><i class="ri-steering-line me-1"></i>${driver.experienceYears} năm KN</span>
                            </div>
                        </div>
                    </div>

                    <c:if test="${not feasibility.feasible}">
                        <div class="alert alert-warning py-2 px-3 small rounded-3 mt-3 mb-0">
                            <i class="ri-time-line me-1"></i><c:out value="${feasibility.reason}" />
                            Vui lòng chọn giờ đón từ <strong>${feasibility.nextAvailableFormatted}</strong> trở đi.
                        </div>
                    </c:if>
                </div>

                <!-- 2. THÔNG TIN HÀNH TRÌNH -->
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <h6 class="fw-bold mb-3" style="color: var(--eco-dark);">
                        <i class="ri-map-pin-range-line text-success me-2"></i>1. Thông tin hành trình
                    </h6>

                    <div class="row g-3">
                        <div class="col-md-4 eco-input-group">
                            <label>Loại chuyến</label>
                            <select name="tripType" id="rdTripType" class="form-select">
                                <option value="ONE_WAY" ${selectedTripType == 'ONE_WAY' ? 'selected' : ''}>Một chiều</option>
                                <option value="ROUND_TRIP" ${selectedTripType == 'ROUND_TRIP' ? 'selected' : ''}>Khứ hồi (-15% lượt về)</option>
                                <option value="AIRPORT" ${selectedTripType == 'AIRPORT' ? 'selected' : ''}>Đưa đón sân bay</option>
                            </select>
                        </div>
                        <div class="col-md-4 eco-input-group">
                            <label>Quãng đường ước tính (km)</label>
                            <input type="number" name="distanceKm" id="rdDistanceKm" class="form-control"
                                   value="${selectedKm}" min="2" max="500" required>
                        </div>
                        <div class="col-md-4 eco-input-group">
                            <label>Thời gian đón</label>
                            <input type="datetime-local" name="pickupTime" id="rdPickupTime" class="form-control"
                                   value="${selectedTimeISO}" required>
                        </div>

                        <div class="col-md-6 eco-input-group">
                            <label>Điểm đón</label>
                            <input type="text" name="pickupAddress" id="rdPickupAddress" class="form-control"
                                   placeholder="Số nhà, tên đường, sân bay..." required>
                        </div>
                        <div class="col-md-6 eco-input-group">
                            <label>Điểm đến</label>
                            <input type="text" name="dropoffAddress" id="rdDropoffAddress" class="form-control"
                                   placeholder="Địa chỉ trả khách..." required>
                        </div>

                        <div class="col-12 eco-input-group">
                            <label>Ghi chú cho tài xế</label>
                            <input type="text" name="note" id="rdNote" class="form-control"
                                   placeholder="VD: Có hành lý, đón tại sảnh...">
                        </div>
                    </div>
                </div>

                <!-- 3. PHƯƠNG THỨC THANH TOÁN & VOUCHER -->
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <h6 class="fw-bold mb-3" style="color: var(--eco-dark);">
                        <i class="ri-secure-payment-line text-success me-2"></i>2. Phương thức thanh toán
                    </h6>

                    <div class="d-grid gap-2 mb-3">
                        <label class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3 ride-pay-opt"
                               data-method="BANK" style="cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="paymentMethod" value="BANK" checked>
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-qr-code-line me-1" style="color: #a50064;"></i>Thanh toán QR MoMo
                                    </div>
                                    <div class="small text-secondary">Quét mã QR MoMo hoặc thanh toán qua thẻ liên kết</div>
                                </div>
                            </div>
                            <span class="badge rounded-pill" style="background: #fdf2f8; color: #a50064;">QR MoMo</span>
                        </label>

                        <label class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3 ride-pay-opt"
                               data-method="ZALOPAY" style="cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="paymentMethod" value="ZALOPAY">
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-qr-scan-2-line text-primary me-1"></i>Thanh toán QR ZaloPay
                                    </div>
                                    <div class="small text-secondary">Quét mã QR ZaloPay hoặc cổng thanh toán trực tuyến</div>
                                </div>
                            </div>
                            <span class="badge bg-primary-subtle text-primary rounded-pill">QR ZaloPay</span>
                        </label>

                        <label class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3 ride-pay-opt"
                               data-method="WALLET" style="cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="paymentMethod" value="WALLET">
                                <div>
                                    <div class="fw-bold text-dark"><i class="ri-wallet-3-fill text-success me-1"></i>Ví điện tử XanhDi</div>
                                    <div class="small text-secondary">
                                        <c:choose>
                                            <c:when test="${not empty sessionScope.currentUser}">
                                                Số dư khả dụng: <strong class="text-success"><fmt:formatNumber value="${walletBalance}" type="number" groupingUsed="true" />đ</strong>
                                            </c:when>
                                            <c:otherwise>Đăng nhập để sử dụng số dư Ví XanhDi</c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                            <span class="badge bg-success-subtle text-success rounded-pill">Ví XanhDi</span>
                        </label>

                        <label class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3 ride-pay-opt"
                               data-method="CASH" style="cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="paymentMethod" value="CASH">
                                <div>
                                    <div class="fw-bold text-dark"><i class="ri-money-dollar-circle-line text-secondary me-1"></i>Tiền mặt khi kết thúc chuyến</div>
                                    <div class="small text-secondary">Thanh toán trực tiếp cho tài xế sau khi hoàn thành chuyến</div>
                                </div>
                            </div>
                        </label>
                    </div>

                    <!-- MÃ ƯU ĐÃI (ẨN KHI CHỌN TIỀN MẶT) -->
                    <div id="rdVoucherSection" class="pt-3 border-top" style="border-color: var(--border-soft) !important;">
                        <label class="small fw-semibold mb-2 d-block">Mã ưu đãi</label>
                        <div class="input-group mb-2">
                            <input type="text" name="voucherCode" id="rdVoucherInput" class="form-control text-uppercase"
                                   placeholder="Nhập mã ưu đãi ngay...">
                            <button type="button" id="rdApplyVoucherBtn" class="btn btn-eco-outline">Áp dụng</button>
                            <button type="button" id="rdClearVoucherBtn" class="btn btn-outline-secondary">Gỡ</button>
                        </div>
                        <div id="rdVoucherMsg" class="small text-secondary mb-2">Không sử dụng voucher.</div>

                        <div class="d-flex flex-wrap gap-2">
                            <c:forEach var="v" items="${vouchers}">
                                <button type="button"
                                        class="btn btn-sm btn-outline-secondary rounded-pill rd-voucher-chip"
                                        data-channel="${v.paymentChannel}"
                                        data-code="${v.code}"
                                        data-type="${v.discountType}"
                                        data-val="${v.value}"
                                        data-max="${v.maxDiscount}"
                                        data-min="${v.minOrderAmount}">
                                    <i class="ri-coupon-3-line me-1"></i>${v.code} • ${v.title}
                                </button>
                            </c:forEach>
                        </div>
                    </div>
                </div>
            </div>

            <!-- CỘT PHẢI -->
            <div class="col-lg-5">
                <div class="bg-white border rounded-4 p-4 shadow-sm sticky-top" style="top: 88px; border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold pb-3 mb-3 border-bottom" style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                        Chi tiết cước chuyến
                    </h5>

                    <div class="d-grid gap-2 small mb-3">
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Cước cơ bản (<span id="sumKmText">${selectedKm}</span> km):</span>
                            <strong id="sumBaseFare"><fmt:formatNumber value="${fare.baseFare}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between text-success">
                            <span>Ưu đãi xe điện EV:</span>
                            <strong id="sumEvDiscount">-<fmt:formatNumber value="${fare.evDiscount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between text-success">
                            <span>Giảm giá Voucher:</span>
                            <strong id="sumVoucherDiscount">-0đ</strong>
                        </div>
                    </div>

                    <div class="p-3 rounded-3 mb-3" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                        <div class="d-flex justify-content-between align-items-baseline">
                            <span class="fw-bold text-dark">Tổng thanh toán:</span>
                            <strong class="fs-4 text-success" id="sumFinalFare"><fmt:formatNumber value="${fare.subtotalBeforeVoucher}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="small text-secondary mt-1" id="sumPayHint">
                            Thanh toán trực tuyến an toàn qua mã QR MoMo.
                        </div>
                    </div>

                    <div id="rdWalletWarn" class="alert alert-warning py-2 px-3 small rounded-3 mb-3 d-none">
                        Số dư Ví XanhDi chưa đủ. <a href="${ctx}/wallet" class="fw-semibold text-decoration-none">Nạp thêm vào ví</a> hoặc chọn phương thức khác.
                    </div>

                    <c:choose>
                        <c:when test="${empty sessionScope.currentUser}">
                            <a href="${ctx}/login" class="btn btn-eco w-100 py-2 fw-semibold" style="height: 48px;">
                                <i class="ri-login-circle-line me-1"></i>Đăng nhập để đặt xe
                            </a>
                        </c:when>
                        <c:when test="${isSelfDriver}">
                            <button type="button" class="btn btn-secondary w-100 py-2" disabled>
                                Không thể tự đặt chuyến của chính mình
                            </button>
                        </c:when>
                        <c:otherwise>
                            <button type="button" id="rdSubmitBtn" class="btn btn-eco w-100 py-2 fw-semibold" style="height: 48px;">
                                <i class="ri-qr-code-line me-1"></i>Thanh toán qua QR MoMo
                            </button>
                        </c:otherwise>
                    </c:choose>

                    <div class="small text-secondary mt-3" style="font-size: 0.76rem; line-height: 1.5;">
                        <i class="ri-shield-check-line text-success me-1"></i>
                        Hoàn tiền 100% nếu hủy trước khi tài xế nhận hoặc tài xế hủy chuyến.
                    </div>
                </div>
            </div>
        </div>
    </form>
</main>

<script>
(function () {
    const vehicleClass = "${driver.vehicleClass}";
    const driverId = "${driver.id}";
    const isLoggedIn = ${not empty sessionScope.currentUser ? 'true' : 'false'};
    const walletBalance = Number("${walletBalance != null ? walletBalance : 0}") || 0;

    const form = document.getElementById("rideBookingForm");
    const tripTypeEl = document.getElementById("rdTripType");
    const kmEl = document.getElementById("rdDistanceKm");
    const pickupTimeEl = document.getElementById("rdPickupTime");
    const pickupAddrEl = document.getElementById("rdPickupAddress");
    const dropoffAddrEl = document.getElementById("rdDropoffAddress");
    const noteEl = document.getElementById("rdNote");

    const voucherSection = document.getElementById("rdVoucherSection");
    const voucherInput = document.getElementById("rdVoucherInput");
    const voucherMsg = document.getElementById("rdVoucherMsg");
    const walletWarn = document.getElementById("rdWalletWarn");
    const submitBtn = document.getElementById("rdSubmitBtn");

    let activeVoucherCode = "";
    let showVoucherFeedback = false;

    function fmt(n) {
        return Math.max(0, Math.round(n)).toLocaleString("vi-VN") + "đ";
    }

    function getMethod() {
        const r = document.querySelector('input[name="paymentMethod"]:checked');
        return r ? r.value : "BANK";
    }

    function isQrMethod(method) {
        return method === "BANK" || method === "ZALOPAY";
    }

    function calcFareClient(tripType, km) {
        const dist = Math.max(2, parseInt(km, 10) || 2);
        let openFee = 25000, perKm = 17000, isEV = false, evCap = 0;
        if (vehicleClass === "EV_4" || vehicleClass === "EV_5") {
            openFee = 20000; perKm = 13000; isEV = true; evCap = 300000;
        } else if (vehicleClass === "EV_7") {
            openFee = 25000; perKm = 16000; isEV = true; evCap = 400000;
        }
        let raw = openFee + dist * perKm;
        if (tripType === "ROUND_TRIP") raw = Math.round(raw * 1.85);
        else if (tripType === "AIRPORT") raw += 30000;

        const evDiscount = isEV ? Math.min(Math.round(raw * 0.15), evCap) : 0;
        const subtotal = Math.max(0, raw - evDiscount);
        return { dist, baseFare: raw, evDiscount, subtotal };
    }

    function calcVoucher(method, subtotal) {
        const chips = Array.from(document.querySelectorAll(".rd-voucher-chip"));
        const code = (activeVoucherCode || "").trim().toUpperCase();
        const effectiveChannel = isQrMethod(method) ? "BANK" : method;

        chips.forEach(function (ch) {
            const matchChannel = ch.dataset.channel === effectiveChannel;
            ch.classList.toggle("d-none", !matchChannel);
            const active = Boolean(code && ch.dataset.code === code && matchChannel);
            ch.classList.toggle("btn-success", active);
            ch.classList.toggle("btn-outline-secondary", !active);
        });

        // Không có voucher: trả 0đ và giữ thông báo trung lập, không báo lỗi
        if (method === "CASH" || !code) {
            voucherMsg.className = "small text-secondary mb-2";
            voucherMsg.textContent = "Không sử dụng voucher.";
            return 0;
        }

        const matched = chips.find(function (c) { return c.dataset.code === code; });
        if (!matched) {
            if (showVoucherFeedback) {
                voucherMsg.className = "small text-danger mb-2";
                voucherMsg.textContent = "Không tìm thấy mã ưu đãi " + code + ".";
            } else {
                voucherMsg.className = "small text-secondary mb-2";
                voucherMsg.textContent = "Nhấn Áp dụng để kiểm tra mã " + code + ".";
            }
            return 0;
        }

        if (matched.dataset.channel !== effectiveChannel) {
            if (showVoucherFeedback) {
                voucherMsg.className = "small text-warning-emphasis mb-2";
                voucherMsg.textContent = "Mã " + code + " không áp dụng cho phương thức này (có thể đặt không cần voucher).";
            } else {
                voucherMsg.className = "small text-secondary mb-2";
                voucherMsg.textContent = "Nhấn Áp dụng để dùng mã " + code + ".";
            }
            return 0;
        }

        const minOrder = Number(matched.dataset.min) || 0;
        if (subtotal < minOrder) {
            if (showVoucherFeedback) {
                voucherMsg.className = "small text-warning-emphasis mb-2";
                voucherMsg.textContent = "Chuyến tối thiểu " + fmt(minOrder) + " mới áp dụng được mã " + code + ".";
            } else {
                voucherMsg.className = "small text-secondary mb-2";
                voucherMsg.textContent = "Nhấn Áp dụng để kiểm tra mã " + code + ".";
            }
            return 0;
        }

        const val = Number(matched.dataset.val) || 0;
        const maxD = Number(matched.dataset.max) || subtotal;
        let disc = matched.dataset.type === "PERCENT" ? Math.round(subtotal * val / 100) : val;
        if (maxD > 0) disc = Math.min(disc, maxD);
        disc = Math.min(disc, subtotal);

        voucherMsg.className = "small text-success fw-semibold mb-2";
        voucherMsg.textContent = "Đã áp dụng mã " + code + " (-" + fmt(disc) + ").";
        return disc;
    }

    function refreshUI() {
        const method = getMethod();
        const f = calcFareClient(tripTypeEl.value, kmEl.value);

        document.querySelectorAll(".ride-pay-opt").forEach(function (lbl) {
            const active = lbl.dataset.method === method;
            lbl.style.borderColor = active ? "var(--eco-primary)" : "var(--border-soft)";
            lbl.style.background = active ? "#F4FBF7" : "#FFFFFF";
        });

        voucherSection.classList.toggle("d-none", method === "CASH");
        const vDisc = calcVoucher(method, f.subtotal);
        if (voucherInput) {
            voucherInput.value = (vDisc > 0 && activeVoucherCode) ? activeVoucherCode : "";
        }

        const finalFare = Math.max(0, f.subtotal - vDisc);

        document.getElementById("sumKmText").textContent = f.dist;
        document.getElementById("sumBaseFare").textContent = fmt(f.baseFare);
        document.getElementById("sumEvDiscount").textContent = "-" + fmt(f.evDiscount);
        document.getElementById("sumVoucherDiscount").textContent = "-" + fmt(vDisc);
        document.getElementById("sumFinalFare").textContent = fmt(finalFare);

        const hintEl = document.getElementById("sumPayHint");
        const lackWallet = isLoggedIn && method === "WALLET" && walletBalance < finalFare;
        walletWarn.classList.toggle("d-none", !lackWallet);

        if (!submitBtn) return;
        submitBtn.disabled = lackWallet;

        if (method === "BANK") {
            hintEl.textContent = "Thanh toán trực tuyến an toàn qua mã QR MoMo.";
            submitBtn.type = "button";
            submitBtn.innerHTML = '<i class="ri-qr-code-line me-1"></i>Thanh toán qua QR MoMo (' + fmt(finalFare) + ')';
            delete form.dataset.confirmMsg;
        } else if (method === "ZALOPAY") {
            hintEl.textContent = "Thanh toán trực tuyến an toàn qua mã QR ZaloPay.";
            submitBtn.type = "button";
            submitBtn.innerHTML = '<i class="ri-qr-scan-2-line me-1"></i>Thanh toán qua QR ZaloPay (' + fmt(finalFare) + ')';
            delete form.dataset.confirmMsg;
        } else if (method === "WALLET") {
            hintEl.textContent = "Thanh toán tức thì bằng số dư Ví XanhDi.";
            submitBtn.type = "submit";
            submitBtn.innerHTML = '<i class="ri-wallet-3-line me-1"></i>Thanh toán bằng Ví (' + fmt(finalFare) + ')';
            form.dataset.confirmMsg = "Xác nhận thanh toán " + fmt(finalFare) + " từ Ví XanhDi cho chuyến xe này?";
        } else {
            hintEl.textContent = "Thanh toán tiền mặt trực tiếp cho tài xế sau chuyến đi.";
            submitBtn.type = "submit";
            submitBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Đặt chuyến ngay (' + fmt(finalFare) + ')';
            form.dataset.confirmMsg = "Xác nhận đặt chuyến xe và thanh toán tiền mặt " + fmt(finalFare) + " cho tài xế?";
        }
    }

    function openRideQr(method) {
        if (!pickupAddrEl.value.trim() || !dropoffAddrEl.value.trim() || !pickupTimeEl.value) {
            form.reportValidity();
            return;
        }
        if (typeof window.openXanhDiQrGateway !== "function") {
            alert("Không thể mở cổng thanh toán. Vui lòng tải lại trang.");
            return;
        }
        const f = calcFareClient(tripTypeEl.value, kmEl.value);
        const appliedCode = (calcVoucher(method, f.subtotal) > 0 && activeVoucherCode) ? activeVoucherCode : "";

        window.openXanhDiQrGateway({
            gateway: method === "ZALOPAY" ? "ZALOPAY" : "MOMO",
            type: "RIDE",
            driverId: driverId,
            tripType: tripTypeEl.value,
            distanceKm: String(f.dist),
            pickupTime: pickupTimeEl.value,
            pickupAddress: pickupAddrEl.value.trim(),
            dropoffAddress: dropoffAddrEl.value.trim(),
            note: (noteEl.value || "").trim(),
            voucherCode: appliedCode
        });
    }

    if (submitBtn) {
        submitBtn.addEventListener("click", function () {
            const m = getMethod();
            if (isQrMethod(m)) openRideQr(m);
        });
    }

    form.addEventListener("submit", function (e) {
        const m = getMethod();
        if (isQrMethod(m)) {
            e.preventDefault();
            openRideQr(m);
        }
    });

    tripTypeEl.addEventListener("change", refreshUI);
    kmEl.addEventListener("input", refreshUI);

    document.getElementById("rdApplyVoucherBtn").addEventListener("click", function () {
        activeVoucherCode = (voucherInput.value || "").trim().toUpperCase();
        showVoucherFeedback = Boolean(activeVoucherCode);
        refreshUI();
    });

    voucherInput.addEventListener("keydown", function (e) {
        if (e.key === "Enter") {
            e.preventDefault();
            activeVoucherCode = (voucherInput.value || "").trim().toUpperCase();
            showVoucherFeedback = Boolean(activeVoucherCode);
            refreshUI();
        }
    });

    voucherInput.addEventListener("input", function () {
        if (!voucherInput.value.trim()) {
            activeVoucherCode = "";
            showVoucherFeedback = false;
            refreshUI();
        }
    });

    document.getElementById("rdClearVoucherBtn").addEventListener("click", function () {
        activeVoucherCode = "";
        showVoucherFeedback = false;
        voucherInput.value = "";
        refreshUI();
    });

    // Đổi phương thức thanh toán chỉ cập nhật theo lựa chọn hiện tại, không tự ép tick lại MoMo
    document.querySelectorAll('input[name="paymentMethod"]').forEach(function (r) {
        r.addEventListener("change", function () {
            showVoucherFeedback = false;
            refreshUI();
        });
    });

    // Chọn chip voucher: chỉ áp mã, không đổi phương thức thanh toán
    document.querySelectorAll(".rd-voucher-chip").forEach(function (ch) {
        ch.addEventListener("click", function () {
            activeVoucherCode = (ch.dataset.code || "").trim().toUpperCase();
            showVoucherFeedback = Boolean(activeVoucherCode);
            refreshUI();
        });
    });

    refreshUI();
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />