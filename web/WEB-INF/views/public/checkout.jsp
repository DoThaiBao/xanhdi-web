<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Thanh toán đơn thuê xe - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="mb-3 small">
        <a href="${ctx}/car/detail?id=${car.id}" class="text-secondary text-decoration-none">
            <i class="ri-arrow-left-line me-1"></i>Quay lại chỉnh lịch thuê
        </a>
    </div>

    <c:if test="${not empty checkoutError}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3 d-flex align-items-center gap-2">
            <i class="ri-error-warning-fill fs-5"></i>
            <span><c:out value="${checkoutError}" /></span>
        </div>
    </c:if>
    <c:if test="${param.topup == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3 d-flex align-items-center gap-2">
            <i class="ri-checkbox-circle-fill fs-5"></i>
            <span>Đã nạp tiền vào Ví XanhDi thành công! Bạn có thể tiến hành thanh toán ngay.</span>
        </div>
    </c:if>

    <form action="${ctx}/rental/checkout" method="post" id="checkoutForm"
          data-confirm-title="Xác nhận thanh toán đơn thuê"
          data-confirm-msg="Bạn có chắc chắn muốn xác nhận thanh toán và xuất hóa đơn cho đơn thuê xe này không?"
          data-confirm-btn="Đồng ý thanh toán">
        <div class="row g-4">
            <!-- CỘT TRÁI: CHỌN NGUỒN TIỀN + VOUCHER THEO PHƯƠNG THỨC -->
            <div class="col-lg-7 d-flex flex-column gap-4">
                <!-- 1. CHỌN PHƯƠNG THỨC THANH TOÁN -->
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold mb-3" style="color: var(--eco-dark);">
                        <i class="ri-secure-payment-line text-success me-2"></i>1. Chọn phương thức thanh toán
                    </h5>

                    <div class="d-grid gap-3">
                        <!-- Lựa chọn 1: Ví điện tử XanhDi -->
                        <label id="cardChannelWallet"
                               class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3 channel-card"
                               style="cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="paymentChannel" value="WALLET" checked>
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-wallet-3-fill text-success me-1"></i>Ví điện tử XanhDi
                                    </div>
                                    <div class="small text-secondary">
                                        Số dư khả dụng:
                                        <strong class="${walletBalance < 0 ? 'text-danger' : 'text-success'}">
                                            <fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ
                                        </strong>
                                        • Hoàn tiền tức thì nếu hủy hợp lệ
                                    </div>
                                </div>
                            </div>
                            <span class="badge bg-success-subtle text-success rounded-pill text-nowrap">Có voucher Ví</span>
                        </label>

                        <!-- Lựa chọn 2: Ngân hàng / VietQR -->
                        <label id="cardChannelBank"
                               class="p-3 rounded-3 border d-flex justify-content-between align-items-center gap-3 channel-card"
                               style="cursor: pointer;">
                            <div class="d-flex align-items-center gap-3">
                                <input class="form-check-input mt-0" type="radio" name="paymentChannel" value="BANK">
                                <div>
                                    <div class="fw-bold text-dark">
                                        <i class="ri-bank-line text-primary me-1"></i>Chuyển khoản Ngân hàng / VietQR
                                    </div>
                                    <div class="small text-secondary">
                                        Quét mã QR ngân hàng 24/7, xác nhận giao dịch tự động
                                    </div>
                                </div>
                            </div>
                            <span class="badge bg-primary-subtle text-primary rounded-pill text-nowrap">Có voucher Bank</span>
                        </label>
                    </div>

                    <!-- Khối cảnh báo thiếu số dư nếu chọn Ví -->
                    <div id="quickTopupBox" class="mt-3 p-3 rounded-3 small d-none"
                         style="background: #FFFBEB; border: 1px solid #FDE68A;">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <span class="text-warning-emphasis fw-semibold">
                                <i class="ri-error-warning-line me-1"></i>Số dư Ví chính chưa đủ cho giao dịch này. Vui lòng nạp thêm hoặc chọn Ngân hàng / VietQR.
                            </span>
                            <a href="${ctx}/wallet" class="btn btn-eco-outline btn-sm bg-white text-nowrap">
                                <i class="ri-add-circle-line me-1"></i>Mở Ví nạp tiền
                            </a>
                        </div>
                    </div>

                    <!-- Khối QR ngân hàng (hiện khi chọn BANK) -->
                    <div id="bankQrBox" class="mt-3 p-3 rounded-3 small d-none"
                         style="background: var(--eco-bg); border: 1px dashed var(--eco-primary);">
                        <div class="fw-bold text-dark mb-1">
                            <i class="ri-qr-code-line text-success me-1"></i>Thông tin chuyển khoản VietQR (Demo)
                        </div>
                        <div class="text-secondary" style="line-height: 1.6;">
                            Ngân hàng: <strong>Vietcombank</strong> • STK: <strong>1028868868</strong> • Chủ TK: <strong>CONG TY XANHDI</strong><br>
                            Số tiền chuyển: <strong class="text-success" id="bankTransferAmount">0đ</strong> •
                            Nội dung CK: <strong>XANHDI <c:out value="${car.licensePlate}" /></strong>
                        </div>
                    </div>
                </div>

                <!-- 2. Ô NHẬP & CHỌN VOUCHER PHÙ HỢP PHƯƠNG THỨC -->
                <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                        <h5 class="fw-bold mb-0" style="color: var(--eco-dark);">
                            <i class="ri-coupon-3-line text-success me-2"></i>2. Mã ưu đãi (Voucher)
                        </h5>
                        <span class="small text-secondary">XanhDi trợ giá 100% • Không trừ vào tiền Chủ xe</span>
                    </div>

                    <div class="input-group mb-2">
                        <input type="text" name="voucherCode" id="voucherInput" class="form-control text-uppercase"
                               placeholder="Nhập mã giảm giá hoặc chọn bên dưới...">
                        <button type="button" id="applyVoucherBtn" class="btn btn-eco px-3">Áp dụng</button>
                        <button type="button" id="clearVoucherBtn" class="btn btn-eco-outline px-3">Gỡ</button>
                    </div>
                    <div id="voucherMsg" class="small mb-3 text-secondary">
                        Chọn phương thức thanh toán để thấy các voucher tương ứng.
                    </div>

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
                                            <span class="fw-bold text-success small"><c:out value="${v.code}" /></span>
                                            <span class="badge bg-light text-secondary border" style="font-size: 0.7rem;">
                                                ${v.paymentChannel == 'WALLET' ? 'Ví XanhDi' : 'Ngân hàng'}
                                            </span>
                                        </div>
                                        <div class="fw-semibold small text-dark"><c:out value="${v.title}" /></div>
                                        <div class="text-secondary" style="font-size: 0.74rem;"><c:out value="${v.description}" /></div>
                                    </div>
                                    <button type="button" class="btn btn-eco-outline btn-sm mt-2 py-1 w-100 btn-pick-voucher">
                                        Áp dụng mã này
                                    </button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>

            <!-- CỘT PHẢI: TÓM TẮT ĐƠN, PHÍ SÀN MINH BẠCH & NÚT THANH TOÁN -->
            <div class="col-lg-5">
                <div class="bg-white border rounded-4 p-4 shadow-sm sticky-top"
                     style="top: 88px; border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold pb-3 mb-3 border-bottom"
                        style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                        Chi tiết thanh toán
                    </h5>

                    <div class="d-flex gap-3 mb-3 pb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                        <img src="${car.thumbnail}" class="rounded-3 object-fit-cover"
                             style="width: 82px; height: 64px;" alt="<c:out value='${car.name}'/>">
                        <div class="small">
                            <div class="fw-bold text-dark"><c:out value="${car.name}" /></div>
                            <div class="text-secondary"><c:out value="${car.licensePlate}" /> • ${pb.days} ngày</div>
                            <div class="text-success fw-semibold">
                                ${draft.paymentPlan == 'FULL' ? 'Gói: Thanh toán đủ 100%' : 'Gói: Đặt cọc 30% giữ lịch'}
                            </div>
                        </div>
                    </div>

                    <div class="d-grid gap-2 small mb-3">
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Giá thuê (${pb.days} ngày):</span>
                            <strong><fmt:formatNumber value="${pb.baseAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between text-success">
                            <span>Ưu đãi xe điện EV:</span>
                            <strong>-<fmt:formatNumber value="${pb.discountAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between">
                            <span class="text-secondary">Bảo hiểm &amp; giao xe:</span>
                            <strong><fmt:formatNumber value="${pb.insuranceAmount + pb.deliveryFee}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between text-success">
                            <span>Giảm giá Voucher:</span>
                            <strong id="coVoucherDiscount">-0đ</strong>
                        </div>
                    </div>

                    <div class="p-3 rounded-3 mb-3" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                        <div class="d-flex justify-content-between small mb-1">
                            <span>Tổng giá trị đơn sau giảm:</span>
                            <strong id="coFinalTotal">
                                <fmt:formatNumber value="${pb.totalAmount}" type="number" groupingUsed="true" />đ
                            </strong>
                        </div>
                        <div class="d-flex justify-content-between align-items-baseline pt-2 border-top"
                             style="border-color: #b7e6d1 !important;">
                            <span class="fw-bold text-dark">Thanh toán ngay:</span>
                            <strong class="fs-4 text-success" id="coPayNow">0đ</strong>
                        </div>
                    </div>

                    <div class="small text-secondary mb-3" style="font-size: 0.76rem; line-height: 1.55;">
                        <i class="ri-shield-check-line text-success me-1"></i>
                        Tiền thanh toán online được bảo vệ tại <strong>Quỹ tạm giữ an toàn 24h</strong> của XanhDi sau khi hoàn tất chuyến. Phí sàn 10% (<fmt:formatNumber value="${pb.platformFee}" type="number" groupingUsed="true" />đ) chỉ khấu trừ vào phần đối soát của Chủ xe, không thu thêm của khách hàng.
                    </div>

                    <button type="submit" id="confirmPayBtn" class="btn btn-eco w-100 py-2" style="height: 48px;">
                        <i class="ri-lock-2-line me-1"></i>Xác nhận thanh toán &amp; Xuất hóa đơn
                    </button>
                </div>
            </div>
        </div>
    </form>
</main>

<script>
    (function initCheckout() {
        const baseAmount = Number('${pb.baseAmount}') || 0;
        const evDiscount = Number('${pb.discountAmount}') || 0;
        const subtotalBeforeVoucher = Number('${pb.totalAmount}') || 0;
        const walletBalance = Number('${walletBalance != null ? walletBalance : 0}') || 0;
        const isFullPlan = '${draft.paymentPlan}' === 'FULL';

        const checkoutForm = document.getElementById('checkoutForm');
        const channelRadios = document.querySelectorAll('input[name="paymentChannel"]');
        const cardWallet = document.getElementById('cardChannelWallet');
        const cardBank = document.getElementById('cardChannelBank');
        const voucherCards = document.querySelectorAll('.voucher-card-wrap');
        const voucherInput = document.getElementById('voucherInput');
        const voucherMsg = document.getElementById('voucherMsg');
        const applyVoucherBtn = document.getElementById('applyVoucherBtn');
        const clearVoucherBtn = document.getElementById('clearVoucherBtn');
        const quickTopupBox = document.getElementById('quickTopupBox');
        const bankQrBox = document.getElementById('bankQrBox');
        const bankTransferAmount = document.getElementById('bankTransferAmount');
        const confirmPayBtn = document.getElementById('confirmPayBtn');

        let activeChannel = 'WALLET';
        let currentVoucherCode = '';
        let currentVoucherDiscount = 0;

        function getSelectedChannel() {
            const checked = document.querySelector('input[name="paymentChannel"]:checked');
            return checked ? checked.value : 'WALLET';
        }

        function styleChannelCards() {
            const isWallet = activeChannel === 'WALLET';
            cardWallet.style.borderColor = isWallet ? 'var(--eco-primary)' : 'var(--border-soft)';
            cardWallet.style.background = isWallet ? '#F4FBF7' : '#FFFFFF';
            cardBank.style.borderColor = !isWallet ? '#0D6EFD' : 'var(--border-soft)';
            cardBank.style.background = !isWallet ? '#F4F8FF' : '#FFFFFF';
        }

        function highlightActiveVoucher() {
            voucherCards.forEach(wrap => {
                const item = wrap.querySelector('.voucher-item');
                const btn = wrap.querySelector('.btn-pick-voucher');
                const isSelected = currentVoucherCode && wrap.dataset.code === currentVoucherCode;
                item.style.borderColor = isSelected ? 'var(--eco-primary)' : 'var(--border-soft)';
                item.style.background = isSelected ? '#F4FBF7' : '#FFFFFF';
                btn.classList.toggle('btn-eco', isSelected);
                btn.classList.toggle('btn-eco-outline', !isSelected);
                btn.textContent = isSelected ? 'Đang áp dụng' : 'Áp dụng mã này';
            });
        }

        function filterVouchers() {
            activeChannel = getSelectedChannel();
            styleChannelCards();
            bankQrBox.classList.toggle('d-none', activeChannel !== 'BANK');

            voucherCards.forEach(card => {
                const match = card.dataset.channel === activeChannel;
                card.classList.toggle('d-none', !match);
            });

            applyVoucherByCode(voucherInput.value);
        }

        function applyVoucherByCode(rawCode) {
            const code = (rawCode || '').trim().toUpperCase();
            currentVoucherDiscount = 0;
            currentVoucherCode = '';

            if (!code) {
                voucherMsg.className = 'small mb-3 text-secondary';
                voucherMsg.textContent = 'Chọn mã giảm giá dành riêng cho ' + (activeChannel === 'WALLET' ? 'Ví XanhDi.' : 'Ngân hàng / VietQR.');
                highlightActiveVoucher();
                updateSummary();
                return;
            }

            const card = Array.from(voucherCards).find(c => c.dataset.code === code);
            if (!card) {
                voucherMsg.className = 'small mb-3 text-danger';
                voucherMsg.textContent = 'Mã "' + code + '" không tồn tại.';
            } else if (card.dataset.channel !== activeChannel) {
                voucherInput.value = '';
                voucherMsg.className = 'small mb-3 text-warning-emphasis';
                voucherMsg.textContent = 'Đã tự động gỡ mã ' + code + ' vì chỉ áp dụng cho phương thức khác.';
            } else if (subtotalBeforeVoucher < Number(card.dataset.min)) {
                voucherMsg.className = 'small mb-3 text-danger';
                voucherMsg.textContent = 'Mã ' + code + ' yêu cầu đơn từ ' + Number(card.dataset.min).toLocaleString('vi-VN') + 'đ.';
            } else {
                const type = card.dataset.type;
                const val = Number(card.dataset.val);
                const maxD = Number(card.dataset.max);
                const rawD = type === 'PERCENT' ? Math.min(Math.round(subtotalBeforeVoucher * (val / 100)), maxD) : val;
                const legalCap = Math.round(baseAmount * 0.50);
                const allowedExtra = Math.max(0, legalCap - evDiscount);
                currentVoucherDiscount = Math.min(rawD, Math.min(allowedExtra, subtotalBeforeVoucher));
                currentVoucherCode = code;

                voucherMsg.className = 'small mb-3 text-success fw-semibold';
                voucherMsg.textContent = 'Đã áp dụng ' + code + ' (-' + currentVoucherDiscount.toLocaleString('vi-VN') + 'đ).';
            }

            highlightActiveVoucher();
            updateSummary();
        }

        function updateSummary() {
            const finalTotal = Math.max(0, subtotalBeforeVoucher - currentVoucherDiscount);
            const payNow = isFullPlan ? finalTotal : Math.round(finalTotal * 0.30);

            document.getElementById('coVoucherDiscount').textContent = '-' + currentVoucherDiscount.toLocaleString('vi-VN') + 'đ';
            document.getElementById('coFinalTotal').textContent = finalTotal.toLocaleString('vi-VN') + 'đ';
            document.getElementById('coPayNow').textContent = payNow.toLocaleString('vi-VN') + 'đ';
            if (bankTransferAmount) {
                bankTransferAmount.textContent = payNow.toLocaleString('vi-VN') + 'đ';
            }

            const lackWallet = (activeChannel === 'WALLET' && walletBalance < payNow);
            quickTopupBox.classList.toggle('d-none', !lackWallet);
            confirmPayBtn.disabled = lackWallet;
            confirmPayBtn.innerHTML = lackWallet
                ? '<i class="ri-error-warning-line me-1"></i>Số dư Ví chính không đủ'
                : '<i class="ri-lock-2-line me-1"></i>Xác nhận thanh toán ' + payNow.toLocaleString('vi-VN') + 'đ';

            // Cập nhật nội dung hộp thoại xác nhận cho chính xác theo giao dịch hiện tại
            const channelLabel = activeChannel === 'WALLET' ? 'Ví điện tử XanhDi' : 'Chuyển khoản Ngân hàng / VietQR';
            const voucherNote = currentVoucherCode ? ' (đã áp mã ' + currentVoucherCode + ')' : '';
            checkoutForm.dataset.confirmMsg = 'Bạn chắc chắn muốn thanh toán ' + payNow.toLocaleString('vi-VN')
                + 'đ qua ' + channelLabel + voucherNote
                + '? Khoản thanh toán sẽ được bảo vệ trong Quỹ tạm giữ an toàn 24h và tự động xuất hóa đơn.';
        }

        channelRadios.forEach(r => r.addEventListener('change', filterVouchers));
        applyVoucherBtn.addEventListener('click', () => applyVoucherByCode(voucherInput.value));
        voucherInput.addEventListener('keydown', (e) => {
            if (e.key === 'Enter') {
                e.preventDefault();
                applyVoucherByCode(voucherInput.value);
            }
        });
        clearVoucherBtn.addEventListener('click', () => {
            voucherInput.value = '';
            applyVoucherByCode('');
        });

        document.querySelectorAll('.voucher-item').forEach(item => {
            item.addEventListener('click', () => {
                const wrap = item.closest('.voucher-card-wrap');
                voucherInput.value = wrap.dataset.code;
                applyVoucherByCode(wrap.dataset.code);
            });
        });

        filterVouchers();
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />