<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Thanh toán đơn thuê xe - XanhDi" scope="request" />
<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="mb-4">
        <span class="eco-pill mb-2"><i class="ri-secure-payment-line text-success"></i> Bước 3 • Thanh toán &amp; Xuất hóa đơn</span>
        <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Thanh toán đơn thuê xe XanhDi</h1>
    </div>

    <c:if test="${not empty checkoutError}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3 d-flex align-items-center gap-2">
            <i class="ri-error-warning-fill fs-5"></i>
            <span><c:out value="${checkoutError}" /></span>
        </div>
    </c:if>
    <c:if test="${param.topup == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã nạp tiền vào Ví XanhDi thành công! Bạn có thể tiến hành thanh toán ngay.
        </div>
    </c:if>

    <form action="${ctx}/rental/checkout" method="post" id="checkoutForm"
          data-confirm-title="Xác nhận thanh toán bằng Ví XanhDi"
          data-confirm-msg="Bạn có chắc chắn muốn trừ số dư Ví XanhDi và xuất hóa đơn cho đơn thuê xe này không?"
          data-confirm-btn="Xác nhận thanh toán"
          data-loading-text="Đang xử lý thanh toán &amp; xuất hóa đơn...">
        <input type="hidden" name="paymentChannel" id="paymentChannelHidden" value="WALLET">

        <div class="row g-4">
            <!-- CỘT TRÁI: CHỌN PHƯƠNG THỨC THANH TOÁN + VOUCHER -->
            <div class="col-lg-7 d-flex flex-column gap-4">
                <!-- 1. CHỌN PHƯƠNG THỨC THANH TOÁN -->
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold mb-3" style="color: var(--eco-dark);">
                        <i class="ri-secure-payment-line text-success me-2"></i>1. Chọn phương thức thanh toán
                    </h5>

                    <div class="d-grid gap-3">
                        <label id="optWalletLabel"
                               class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3"
                               style="border-color: var(--eco-primary) !important; background: #F4FBF7; cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="payOption" value="WALLET" checked>
                                <div>
                                    <div class="fw-bold text-dark"><i class="ri-wallet-3-fill text-success me-1"></i>Ví điện tử XanhDi</div>
                                    <div class="small text-secondary">
                                        Số dư khả dụng: <strong class="text-success"><fmt:formatNumber value="${walletBalance}" type="number" groupingUsed="true" />đ</strong>
                                        • Hoàn tiền nhanh nếu hủy hợp lệ
                                    </div>
                                </div>
                            </div>
                            <span class="badge bg-success-subtle text-success rounded-pill">Voucher Ví</span>
                        </label>

                        <label id="optMomoLabel"
                               class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3"
                               style="border-color: var(--border-soft) !important; background: #FFFFFF; cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="payOption" value="MOMO">
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-qr-code-line me-1" style="color: #a50064;"></i>Tạo mã QR MoMo
                                    </div>
                                    <div class="small text-secondary">Quét mã QR MoMo hoặc thanh toán qua thẻ liên kết</div>
                                </div>
                            </div>
                            <span class="badge rounded-pill" style="background: #fdf2f8; color: #a50064;">QR MoMo</span>
                        </label>

                        <label id="optZaloPayLabel"
                               class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3"
                               style="border-color: var(--border-soft) !important; background: #FFFFFF; cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="payOption" value="ZALOPAY">
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-qr-scan-2-line text-primary me-1"></i>Tạo mã QR ZaloPay
                                    </div>
                                    <div class="small text-secondary">Quét mã QR ZaloPay hoặc cổng thanh toán trực tuyến</div>
                                </div>
                            </div>
                            <span class="badge bg-primary-subtle text-primary rounded-pill">QR ZaloPay</span>
                        </label>
                    </div>

                    <div id="quickTopupBox" class="mt-3 p-3 rounded-3 small d-none" style="background: #FFFBEB; border: 1px solid #FDE68A;">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <span class="text-warning-emphasis fw-semibold">
                                <i class="ri-information-line me-1"></i>Số dư ví chưa đủ cho số tiền cần thanh toán hiện tại.
                            </span>
                            <a href="${ctx}/wallet?returnTo=checkout" class="btn btn-eco-outline btn-sm bg-white">Nạp thêm vào ví</a>
                        </div>
                    </div>

                    <div id="qrChannelInfoBox" class="mt-3 p-3 rounded-3 small d-none" style="background: #F8FAFC; border: 1px dashed #94A3B8;">
                        <div class="fw-bold text-dark mb-1" id="qrChannelTitle">
                            <i class="ri-qr-code-line me-1"></i>Thanh toán qua mã QR
                        </div>
                        <div class="text-secondary">
                            Bấm nút thanh toán ở cột bên phải để khởi tạo mã QR cho số tiền
                            <strong class="text-dark" id="qrPayAmountText">0đ</strong>.
                            Nút xác nhận hoàn tất sẽ tự động mở khóa sau khi giao dịch được xác nhận.
                        </div>
                    </div>
                </div>

                <!-- 2. Ô NHẬP & CHỌN VOUCHER -->
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="fw-bold mb-0" style="color: var(--eco-dark);">
                            <i class="ri-coupon-3-line text-success me-2"></i>2. Mã ưu đãi (Voucher)
                        </h5>
                        <span class="small text-secondary">XanhDi trợ giá 100%</span>
                    </div>

                    <div class="input-group mb-2">
                        <input type="text" name="voucherCode" id="voucherInput" class="form-control text-uppercase"
                               placeholder="Nhập mã ưu đãi ngay...">
                        <button type="button" id="applyVoucherBtn" class="btn btn-eco-outline">Áp dụng</button>
                        <button type="button" id="clearVoucherBtn" class="btn btn-outline-secondary">Gỡ mã</button>
                    </div>
                    <div id="voucherMsg" class="small mb-3 text-secondary">Không sử dụng voucher (không bắt buộc).</div>

                    <div class="row g-2" id="voucherList">
                        <c:forEach var="v" items="${vouchers}">
                            <div class="col-md-6 voucher-card-wrap"
                                 data-channel="${v.paymentChannel}"
                                 data-code="${v.code}"
                                 data-type="${v.discountType}"
                                 data-val="${v.value}"
                                 data-max="${v.maxDiscount}"
                                 data-min="${v.minOrderAmount}">
                                <div class="p-3 rounded-3 border h-100 d-flex flex-column justify-content-between voucher-item"
                                     style="border-color: var(--border-soft) !important; cursor: pointer;">
                                    <div>
                                        <div class="d-flex justify-content-between align-items-center mb-1">
                                            <span class="fw-bold text-success small">${v.code}</span>
                                            <span class="badge bg-light text-secondary border" style="font-size: 0.7rem;">
                                                ${v.paymentChannel == 'WALLET' ? 'Ví XanhDi' : 'Thanh toán QR'}
                                            </span>
                                        </div>
                                        <div class="fw-semibold small text-dark">${v.title}</div>
                                        <div class="text-secondary" style="font-size: 0.74rem;">${v.description}</div>
                                    </div>
                                    <button type="button" class="btn btn-eco-outline btn-sm mt-2 py-1 w-100 btn-pick-voucher">Áp dụng mã này</button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>

            <!-- CỘT PHẢI: TÓM TẮT ĐƠN & NÚT THANH TOÁN -->
            <div class="col-lg-5">
                <div class="bg-white border rounded-4 p-4 shadow-sm sticky-top" style="top: 88px; border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold pb-3 mb-3 border-bottom" style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                        Chi tiết thanh toán
                    </h5>

                    <div class="d-flex gap-3 mb-3 pb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                        <img src="${car.thumbnail}" class="rounded-3 object-fit-cover" style="width: 82px; height: 64px;" alt="${car.name}">
                        <div class="small">
                            <div class="fw-bold text-dark"><c:out value="${car.name}" /></div>
                            <div class="text-secondary"><c:out value="${car.licensePlate}" /> • ${pbDays} ngày</div>
                            <div class="text-success fw-semibold">
                                ${draft.paymentPlan == 'FULL' ? 'Gói: Thanh toán đủ 100%' : 'Gói: Đặt cọc 30% giữ lịch'}
                            </div>
                            <div class="text-secondary" style="font-size: 0.75rem;">
                                <c:choose>
                                    <c:when test="${draft.deliveryMode == 'HOME_DELIVERY'}">
                                        Giao tận nơi (${draft.kmEstimate} km): <c:out value="${draft.deliveryAddress}" />
                                    </c:when>
                                    <c:otherwise>
                                        Khách tự tới lấy xe tại địa chỉ chủ xe
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>

                    <div class="d-grid gap-2 small mb-3">
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Giá thuê (${pbDays} ngày):</span>
                            <strong><fmt:formatNumber value="${pbBaseAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between text-success">
                            <span>Ưu đãi xe điện EV:</span>
                            <strong>-<fmt:formatNumber value="${pbDiscountAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Bảo hiểm chuyến đi:</span>
                            <strong><fmt:formatNumber value="${pbInsuranceAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Phí giao xe tận nơi:</span>
                            <strong class="${pbDeliveryFee > 0 ? 'text-primary' : ''}">
                                <fmt:formatNumber value="${pbDeliveryFee}" type="number" groupingUsed="true" />đ
                            </strong>
                        </div>
                        <div class="d-flex justify-content-between text-success">
                            <span>Giảm giá Voucher:</span>
                            <strong id="coVoucherDiscount">-0đ</strong>
                        </div>
                    </div>

                    <div class="p-3 rounded-3 mb-3" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                        <div class="d-flex justify-content-between small mb-1">
                            <span>Tổng giá trị đơn sau giảm:</span>
                            <strong id="coFinalTotal"><fmt:formatNumber value="${pbTotalAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between align-items-baseline pt-2 border-top" style="border-color: #b7e6d1 !important;">
                            <span class="fw-bold text-dark">Thanh toán ngay:</span>
                            <strong class="fs-4 text-success" id="coPayNow">0đ</strong>
                        </div>
                    </div>

                    <div class="small text-secondary mb-3" style="font-size: 0.76rem; line-height: 1.5;">
                        <i class="ri-shield-check-line text-success me-1"></i>
                        Tiền thanh toán online được bảo vệ trong <strong>Quỹ tạm giữ XanhDi</strong>. Phí sàn 10% (<fmt:formatNumber value="${pbPlatformFee}" type="number" groupingUsed="true" />đ) chỉ khấu trừ vào phần đối soát của Chủ xe khi chuyến hoàn tất.
                    </div>

                    <button type="submit" id="confirmPayBtn" class="btn btn-eco w-100 py-2 fw-semibold" style="height: 48px;">
                        <i class="ri-wallet-3-line me-1"></i>Thanh toán bằng Ví XanhDi
                    </button>
                </div>
            </div>
        </div>
    </form>
</main>

<script>
(function () {
    const rawTotal = Number("${pbTotalAmount}") || 0;
    const isFull = "${draft.paymentPlan}" === "FULL";
    const walletBalance = Number("${walletBalance}") || 0;

    const form = document.getElementById("checkoutForm");
    const paymentChannelHidden = document.getElementById("paymentChannelHidden");
    const optWallet = document.getElementById("optWalletLabel");
    const optMomo = document.getElementById("optMomoLabel");
    const optZaloPay = document.getElementById("optZaloPayLabel");
    const quickTopupBox = document.getElementById("quickTopupBox");
    const qrChannelInfoBox = document.getElementById("qrChannelInfoBox");
    const qrChannelTitle = document.getElementById("qrChannelTitle");
    const qrPayAmountText = document.getElementById("qrPayAmountText");
    const voucherInput = document.getElementById("voucherInput");
    const applyVoucherBtn = document.getElementById("applyVoucherBtn");
    const clearVoucherBtn = document.getElementById("clearVoucherBtn");
    const voucherMsg = document.getElementById("voucherMsg");
    const discEl = document.getElementById("coVoucherDiscount");
    const finalEl = document.getElementById("coFinalTotal");
    const payNowEl = document.getElementById("coPayNow");
    const confirmPayBtn = document.getElementById("confirmPayBtn");

    let activeVoucherCode = "";
    let showVoucherFeedback = false;

    function getSelectedOption() {
        const checked = document.querySelector('input[name="payOption"]:checked');
        return checked ? checked.value : "WALLET";
    }

    function isQrOption(opt) {
        return opt === "MOMO" || opt === "ZALOPAY";
    }

    function fmt(n) {
        return Math.max(0, Math.round(n)).toLocaleString("vi-VN") + "đ";
    }

    function calcDiscount(opt) {
        const code = (activeVoucherCode || "").trim().toUpperCase();
        const effectiveChannel = isQrOption(opt) ? "BANK" : "WALLET";

        const cards = Array.from(document.querySelectorAll(".voucher-card-wrap"));
        cards.forEach(function (c) {
            const item = c.querySelector(".voucher-item");
            const matchesChannel = c.dataset.channel === effectiveChannel;
            c.style.opacity = matchesChannel ? "1" : "0.55";
            const isSelected = Boolean(code && c.dataset.code === code && matchesChannel);
            item.style.borderColor = isSelected ? "var(--eco-primary)" : "var(--border-soft)";
            item.style.background = isSelected ? "#F4FBF7" : "#FFFFFF";
        });

        // Khi không nhập / không chọn voucher: giữ 0đ và không báo lỗi
        if (!code) {
            voucherMsg.className = "small mb-3 text-secondary";
            voucherMsg.textContent = "Không áp dụng voucher.";
            return 0;
        }

        const matched = cards.find(function (c) { return c.dataset.code === code; });
        if (!matched) {
            if (showVoucherFeedback) {
                voucherMsg.className = "small mb-3 text-danger";
                voucherMsg.textContent = "Không tìm thấy mã voucher " + code + ".";
            } else {
                voucherMsg.className = "small mb-3 text-secondary";
                voucherMsg.textContent = "Nhấn Áp dụng để kiểm tra mã " + code + ".";
            }
            return 0;
        }

        if (matched.dataset.channel !== effectiveChannel) {
            if (showVoucherFeedback) {
                voucherMsg.className = "small mb-3 text-warning-emphasis";
                voucherMsg.textContent = "Mã " + code + " chỉ áp dụng cho kênh "
                    + (matched.dataset.channel === "WALLET" ? "Ví XanhDi" : "Thanh toán QR")
                    + " (bạn vẫn có thể thanh toán bình thường không cần voucher).";
            } else {
                voucherMsg.className = "small mb-3 text-secondary";
                voucherMsg.textContent = "Nhấn Áp dụng để dùng mã " + code + ".";
            }
            return 0;
        }

        const minOrder = Number(matched.dataset.min) || 0;
        if (rawTotal < minOrder) {
            if (showVoucherFeedback) {
                voucherMsg.className = "small mb-3 text-warning-emphasis";
                voucherMsg.textContent = "Mã " + code + " áp dụng cho đơn từ " + fmt(minOrder) + ".";
            } else {
                voucherMsg.className = "small mb-3 text-secondary";
                voucherMsg.textContent = "Nhấn Áp dụng để kiểm tra mã " + code + ".";
            }
            return 0;
        }

        const type = matched.dataset.type;
        const val = Number(matched.dataset.val) || 0;
        const maxDisc = Number(matched.dataset.max) || rawTotal;

        let discount = type === "PERCENT" ? Math.round(rawTotal * val / 100) : val;
        if (maxDisc > 0) discount = Math.min(discount, maxDisc);
        discount = Math.min(discount, rawTotal);

        voucherMsg.className = "small mb-3 text-success fw-semibold";
        voucherMsg.textContent = "Đã áp dụng mã " + code + " (giảm " + fmt(discount) + ").";
        return discount;
    }

    function openQrGatewayFor(opt) {
        if (typeof window.openXanhDiQrGateway !== "function") {
            alert("Không thể mở cổng thanh toán QR. Vui lòng tải lại trang.");
            return;
        }
        const appliedCode = (calcDiscount(opt) > 0 && activeVoucherCode) ? activeVoucherCode : "";
        window.openXanhDiQrGateway({
            gateway: opt === "ZALOPAY" ? "ZALOPAY" : "MOMO",
            type: "CHECKOUT",
            voucherCode: appliedCode
        });
    }

    function refreshUI() {
        const opt = getSelectedOption();
        const isWallet = opt === "WALLET";
        const isMomo = opt === "MOMO";
        const isZalo = opt === "ZALOPAY";

        if (paymentChannelHidden) {
            paymentChannelHidden.value = isWallet ? "WALLET" : "BANK";
        }

        optWallet.style.borderColor = isWallet ? "var(--eco-primary)" : "var(--border-soft)";
        optWallet.style.background = isWallet ? "#F4FBF7" : "#FFFFFF";

        optMomo.style.borderColor = isMomo ? "#a50064" : "var(--border-soft)";
        optMomo.style.background = isMomo ? "#fdf2f8" : "#FFFFFF";

        optZaloPay.style.borderColor = isZalo ? "#0068ff" : "var(--border-soft)";
        optZaloPay.style.background = isZalo ? "#eff6ff" : "#FFFFFF";

        if (qrChannelInfoBox) {
            qrChannelInfoBox.classList.toggle("d-none", isWallet);
            if (!isWallet && qrChannelTitle) {
                qrChannelTitle.innerHTML = isMomo
                    ? '<i class="ri-qr-code-line me-1" style="color:#a50064;"></i>Thanh toán qua mã QR MoMo'
                    : '<i class="ri-qr-scan-2-line text-primary me-1"></i>Thanh toán qua mã QR ZaloPay';
            }
        }

        const discount = calcDiscount(opt);
        if (voucherInput) {
            voucherInput.value = (discount > 0 && activeVoucherCode) ? activeVoucherCode : "";
        }

        const finalTotal = Math.max(0, rawTotal - discount);
        const payNow = isFull ? finalTotal : Math.round(finalTotal * 0.30);

        discEl.textContent = "-" + fmt(discount);
        finalEl.textContent = fmt(finalTotal);
        payNowEl.textContent = fmt(payNow);

        if (!isWallet && qrPayAmountText) {
            qrPayAmountText.textContent = fmt(payNow);
        }

        const enoughWallet = !isWallet || walletBalance >= payNow;
        quickTopupBox.classList.toggle("d-none", enoughWallet);
        confirmPayBtn.disabled = !enoughWallet;

        if (isWallet) {
            confirmPayBtn.type = "submit";
            confirmPayBtn.innerHTML = '<i class="ri-wallet-3-line me-1"></i>Thanh toán bằng Ví (' + fmt(payNow) + ')';
            if (form) {
                form.dataset.confirmMsg = "Xác nhận thanh toán " + fmt(payNow) + " từ Ví XanhDi và xuất hóa đơn?";
            }
        } else if (isMomo) {
            confirmPayBtn.type = "button";
            confirmPayBtn.innerHTML = '<i class="ri-qr-code-line me-1"></i>Tạo mã QR MoMo (' + fmt(payNow) + ')';
            if (form) delete form.dataset.confirmMsg;
        } else {
            confirmPayBtn.type = "button";
            confirmPayBtn.innerHTML = '<i class="ri-qr-scan-2-line me-1"></i>Tạo mã QR ZaloPay (' + fmt(payNow) + ')';
            if (form) delete form.dataset.confirmMsg;
        }
    }

    if (confirmPayBtn) {
        confirmPayBtn.addEventListener("click", function () {
            const opt = getSelectedOption();
            if (isQrOption(opt)) {
                openQrGatewayFor(opt);
            }
        });
    }

    if (form) {
        form.addEventListener("submit", function (e) {
            const opt = getSelectedOption();
            if (isQrOption(opt)) {
                e.preventDefault();
                openQrGatewayFor(opt);
            }
        });
    }

    // Đổi phương thức thanh toán chỉ cập nhật UI theo lựa chọn hiện tại, không tự đổi phương thức khác
    document.querySelectorAll('input[name="payOption"]').forEach(function (r) {
        r.addEventListener("change", function () {
            showVoucherFeedback = false;
            refreshUI();
        });
    });

    if (applyVoucherBtn) {
        applyVoucherBtn.addEventListener("click", function () {
            activeVoucherCode = (voucherInput.value || "").trim().toUpperCase();
            showVoucherFeedback = Boolean(activeVoucherCode);
            refreshUI();
        });
    }

    if (voucherInput) {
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
    }

    if (clearVoucherBtn) {
        clearVoucherBtn.addEventListener("click", function () {
            activeVoucherCode = "";
            showVoucherFeedback = false;
            if (voucherInput) voucherInput.value = "";
            refreshUI();
        });
    }

    // Chọn voucher: giữ nguyên phương thức thanh toán đang chọn của người dùng
    document.querySelectorAll(".voucher-card-wrap").forEach(function (card) {
        card.addEventListener("click", function () {
            activeVoucherCode = (card.dataset.code || "").trim().toUpperCase();
            showVoucherFeedback = Boolean(activeVoucherCode);
            refreshUI();
        });
    });

    refreshUI();
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />