<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Chuyến xe đã đặt - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-route-line text-success"></i> Hành trình có tài xế</span>
            <h2 class="fw-bold fs-3 mb-0" style="color: var(--eco-dark);">Chuyến xe đã đặt</h2>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/wallet" class="btn btn-eco-outline btn-sm">
                <i class="ri-wallet-3-line me-1"></i>Ví: <strong><fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ</strong>
            </a>
            <a href="${ctx}/ride/book" class="btn btn-eco btn-sm"><i class="ri-add-line me-1"></i>Đặt chuyến mới</a>
        </div>
    </div>

    <c:if test="${param.created == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã gửi yêu cầu tới tài xế bạn chọn! Họ tên đầy đủ, SĐT và biển số chính xác sẽ hiển thị ngay khi tài xế xác nhận.
        </div>
    </c:if>
    <c:if test="${param.rated == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-star-fill text-warning me-1"></i>Cảm ơn bạn đã đánh giá! Điểm chất lượng tài xế đã được cập nhật.
        </div>
    </c:if>
    <c:if test="${param.cancelled == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã hủy chuyến thành công. Nếu chuyến đã thanh toán online (Ví / ZaloPay QR), tiền đã được hoàn 100% về Ví XanhDi; chuyến tiền mặt không phát sinh hoàn ví.
        </div>
    </c:if>
    <c:if test="${param.cancelled == 'locked'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3">
            <i class="ri-lock-2-fill me-1"></i><strong>Không thể hủy chuyến:</strong> Tài xế đã xác nhận nhận chuyến này. Theo quy định, sau khi tài xế nhận chuyến, chỉ tài xế mới có quyền hủy — vui lòng gọi trực tiếp tài xế nếu cần hỗ trợ.
        </div>
    </c:if>
    <c:if test="${param.cancelled == '0'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3">
            <i class="ri-error-warning-fill me-1"></i>Không thể hủy chuyến này. Vui lòng kiểm tra lại trạng thái chuyến.
        </div>
    </c:if>

    <c:if test="${empty rides}">
        <div class="service-tile text-center py-5">
            <p class="text-secondary mb-3">Bạn chưa đặt chuyến xe có tài xế nào.</p>
            <a href="${ctx}/ride/book" class="btn btn-eco">Chọn xe &amp; tài xế ngay</a>
        </div>
    </c:if>

    <div class="d-grid gap-3">
        <c:forEach var="r" items="${rides}">
            <c:set var="isRealOnlinePaid" value="${r.paidOnline and r.paymentMethod != 'CASH'}" />
            <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 pb-3 mb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                    <div>
                        <span class="fw-bold text-success me-2">#<c:out value="${r.rideCode}" /></span>
                        <strong><c:out value="${r.tripTypeLabel}" /></strong> •
                        <span class="badge bg-light text-secondary border"><c:out value="${r.vehicleClassLabel}" /></span>
                        <div class="small text-dark fw-semibold mt-1">
                            <i class="ri-map-pin-line text-success me-1"></i><c:out value="${r.pickupAddress}" />
                            <i class="ri-arrow-right-line mx-1 text-secondary"></i>
                            <c:out value="${r.dropoffAddress}" />
                            <span class="text-secondary fw-normal">(${r.distanceKm} km • <c:out value="${r.provinceName}" />)</span>
                        </div>
                        <div class="small text-secondary mt-1">
                            <i class="ri-time-line me-1"></i>Đón: <strong><c:out value="${r.pickupTimeFormatted}" /></strong> • Dự kiến xong: <strong><c:out value="${r.estimatedEndFormatted}" /></strong>
                        </div>
                    </div>
                    <span class="badge rounded-pill ${r.status == 'CANCELLED' || r.status == 'REJECTED' ? 'bg-danger-subtle text-danger' : (r.status == 'PENDING_DRIVER' ? 'bg-warning-subtle text-warning-emphasis' : 'bg-success-subtle text-success')} px-3 py-2">
                        <c:out value="${r.statusLabel}" />
                    </span>
                </div>

                <div class="row g-3 align-items-center small">
                    <div class="col-md-7">
                        <div>
                            Tổng cước: <strong class="text-success fs-6"><fmt:formatNumber value="${r.totalFare}" type="number" groupingUsed="true" />đ</strong> •
                            Thanh toán:
                            <strong>
                                <c:choose>
                                    <c:when test="${r.paymentMethod == 'BANK'}">ZaloPay QR</c:when>
                                    <c:otherwise><c:out value="${r.paymentMethodLabel}" /></c:otherwise>
                                </c:choose>
                            </strong>
                            <c:if test="${isRealOnlinePaid}">
                                <span class="badge bg-success-subtle text-success ms-1">Đã thanh toán</span>
                            </c:if>
                            <c:if test="${r.paymentMethod == 'CASH'}">
                                <span class="badge bg-secondary-subtle text-secondary ms-1">Trả khi đi xe</span>
                            </c:if>
                        </div>

                        <!-- BẢO MẬT THÔNG TIN TÀI XẾ: CHỈ MỞ SAU KHI TÀI XẾ XÁC NHẬN -->
                        <div class="mt-2 p-2 px-3 rounded-3" style="background: var(--eco-bg); border: 1px solid var(--border-soft);">
                            <c:choose>
                                <c:when test="${r.contactRevealed}">
                                    <i class="ri-steering-2-fill text-success me-1"></i>
                                    Tài xế: <strong><c:out value="${r.driverName}" /></strong> •
                                    SĐT: <strong class="text-success"><c:out value="${r.driverPhone}" /></strong> •
                                    Xe: <strong><c:out value="${r.driverVehicleName}" /> (<c:out value="${r.driverLicensePlate}" />)</strong>
                                </c:when>
                                <c:otherwise>
                                    <i class="ri-lock-2-line text-secondary me-1"></i>
                                    Đã chọn: <strong><c:out value="${r.driverShortName}" /></strong> •
                                    Xe: <strong><c:out value="${r.driverVehicleName}" /> (<c:out value="${r.driverMaskedPlate}" />)</strong>
                                    <span class="d-block text-secondary" style="font-size: 0.74rem;">
                                        Họ tên đầy đủ và SĐT tài xế sẽ hiển thị ngay khi tài xế bấm xác nhận chuyến.
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <div class="col-md-5 text-md-end">
                        <c:choose>
                            <%-- CHỈ ĐƯỢC HỦY KHI TÀI XẾ CHƯA NHẬN (PENDING_DRIVER) --%>
                            <c:when test="${r.status == 'PENDING_DRIVER'}">
                                <div class="d-flex flex-column align-items-md-end gap-2">
                                    <span class="text-secondary">Tài xế chưa nhận — bạn có thể hủy miễn phí</span>
                                    <button type="button" class="btn btn-outline-danger btn-sm js-open-cancel-modal"
                                            data-code="<c:out value='${r.rideCode}' />"
                                            data-online="${isRealOnlinePaid ? '1' : '0'}"
                                            data-paid-amount="${isRealOnlinePaid ? r.totalFare : 0}"
                                            data-payment-method="<c:out value='${r.paymentMethod}' />"
                                            data-route="<c:out value='${r.pickupAddress}' /> → <c:out value='${r.dropoffAddress}' />">
                                        <i class="ri-close-circle-line me-1"></i>
                                        <c:choose>
                                            <c:when test="${isRealOnlinePaid}">Hủy chuyến &amp; Hoàn 100% về Ví</c:when>
                                            <c:otherwise>Hủy chuyến</c:otherwise>
                                        </c:choose>
                                    </button>
                                </div>
                            </c:when>

                            <%-- TÀI XẾ ĐÃ NHẬN HOẶC ĐANG CHẠY -> KHÓA QUYỀN HỦY PHÍA KHÁCH --%>
                            <c:when test="${r.status == 'ACCEPTED' || r.status == 'IN_PROGRESS'}">
                                <div class="p-3 rounded-3 text-start d-inline-block" style="background: #F8FAFC; border: 1px solid var(--border-soft); max-width: 100%;">
                                    <div class="fw-semibold text-dark mb-1">
                                        <i class="ri-lock-2-line text-warning me-1"></i>
                                        <c:choose>
                                            <c:when test="${r.status == 'ACCEPTED'}">Tài xế đã nhận — đã khóa hủy phía khách</c:when>
                                            <c:otherwise>Chuyến đi đang diễn ra</c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div class="text-secondary" style="font-size: 0.76rem;">
                                        Sau khi tài xế nhận chuyến, chỉ tài xế mới có quyền hủy. Nếu cần thay đổi đột xuất, vui lòng liên hệ SĐT <strong><c:out value="${r.driverPhone}" /></strong>.
                                    </div>
                                </div>
                            </c:when>

                            <c:when test="${r.status == 'COMPLETED'}">
                                <c:choose>
                                    <c:when test="${not r.rated}">
                                        <button type="button" class="btn btn-eco btn-sm js-open-rate-modal"
                                                data-code="<c:out value='${r.rideCode}' />"
                                                data-driver-name="<c:out value='${r.driverName}' />">
                                            <i class="ri-star-line me-1"></i>Chấm sao tài xế
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="d-inline-block p-2 px-3 rounded-3 text-start" style="background: #F0FDF4; border: 1px solid #BBF7D0;">
                                            <strong class="text-success"><i class="ri-star-fill text-warning me-1"></i>Đã đánh giá ${r.ratingStars}/5 sao</strong>
                                            <c:if test="${not empty r.ratingComment}">
                                                <div class="text-secondary" style="font-size: 0.75rem;">"<c:out value="${r.ratingComment}" />"</div>
                                            </c:if>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>

                            <c:when test="${(r.status == 'CANCELLED' || r.status == 'REJECTED') && r.cancelledBy == 'DRIVER'}">
                                <div class="p-3 rounded-3 text-start" style="background: #FEF2F2; border: 1px solid #FECACA;">
                                    <div class="fw-bold text-danger mb-1"><i class="ri-close-circle-fill me-1"></i><c:out value="${r.statusLabel}" /></div>
                                    <div class="text-secondary" style="font-size: 0.78rem;"><strong>Lý do:</strong> <c:out value="${r.cancelReason}" /></div>
                                    <c:choose>
                                        <c:when test="${r.refundStatus == 'REFUNDED' && r.refundAmount > 0}">
                                            <div class="text-success fw-semibold mt-1" style="font-size: 0.78rem;">
                                                Đã hoàn 100% (<fmt:formatNumber value="${r.refundAmount}" type="number" groupingUsed="true" />đ) về Ví XanhDi.
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="text-secondary mt-1" style="font-size: 0.76rem;">
                                                Đơn thanh toán tiền mặt — không phát sinh hoàn ví.
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </c:when>

                            <c:when test="${r.status == 'CANCELLED'}">
                                <c:choose>
                                    <c:when test="${r.refundStatus != 'NONE' && r.refundAmount > 0}">
                                        <div class="p-3 rounded-3 text-start"
                                             style="background: ${r.refundStatus == 'REFUNDED' ? '#F0FDF4' : '#FFFBEB'}; border: 1px solid ${r.refundStatus == 'REFUNDED' ? '#BBF7D0' : '#FDE68A'};">
                                            <div class="fw-bold ${r.refundStatus == 'REFUNDED' ? 'text-success' : 'text-warning-emphasis'}">
                                                <c:out value="${r.refundStatusLabel}" /> (<fmt:formatNumber value="${r.refundAmount}" type="number" groupingUsed="true" />đ)
                                            </div>
                                            <div class="text-secondary" style="font-size: 0.76rem;">
                                                Về: <strong><c:out value="${r.refundDestinationLabel}" /></strong>
                                                <c:if test="${not empty r.cancelReason}">
                                                    <span class="d-block">Lý do: <c:out value="${r.cancelReason}" /></span>
                                                </c:if>
                                                <c:if test="${r.refundStatus == 'PROCESSING'}">
                                                    <span class="d-block ride-refund-cd fw-semibold text-warning-emphasis" data-seconds="${r.refundRemainingSeconds}">
                                                        Đang chuyển hoàn (còn ${r.refundRemainingSeconds}s)...
                                                    </span>
                                                </c:if>
                                            </div>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="p-3 rounded-3 text-start" style="background: #F8FAFC; border: 1px solid var(--border-soft);">
                                            <div class="fw-semibold text-secondary mb-1">
                                                <i class="ri-information-line me-1"></i>Đã hủy (không phát sinh hoàn ví)
                                            </div>
                                            <c:if test="${not empty r.cancelReason}">
                                                <div class="text-secondary" style="font-size: 0.76rem;">Lý do: <c:out value="${r.cancelReason}" /></div>
                                            </c:if>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>
                        </c:choose>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</main>

<!-- MODAL CHẤM SAO TÀI XẾ -->
<div class="modal fade" id="rateDriverModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/customer/rides" method="post" id="rateDriverForm">
                <input type="hidden" name="action" value="rateDriver">
                <input type="hidden" name="rideCode" id="rdRideCode">
                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold" style="color: var(--eco-dark);">
                        <i class="ri-star-fill text-warning me-1"></i>Đánh giá tài xế <span id="rdDriverName"></span>
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body small d-grid gap-3">
                    <div>
                        <label class="form-label fw-semibold">Chọn số sao chất lượng *</label>
                        <select name="stars" class="form-select form-select-sm" required>
                            <option value="5" selected>5 ★ — Xuất sắc, đúng giờ, xe sạch</option>
                            <option value="4">4 ★ — Tốt, hài lòng</option>
                            <option value="3">3 ★ — Bình thường</option>
                            <option value="2">2 ★ — Chưa hài lòng (trừ 2% chuyên cần)</option>
                            <option value="1">1 ★ — Kém (trừ 2% chuyên cần)</option>
                        </select>
                    </div>
                    <div>
                        <label class="form-label fw-semibold">Nhận xét về chuyến đi</label>
                        <textarea name="comment" rows="3" class="form-control form-control-sm"
                                  placeholder="VD: Tài xế lái êm, đón đúng giờ, hỗ trợ hành lý nhiệt tình..."></textarea>
                    </div>
                </div>
                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-eco-outline btn-sm" data-bs-dismiss="modal">Để sau</button>
                    <button type="submit" class="btn btn-eco btn-sm">Gửi đánh giá</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL 1: NHẬP LÝ DO HỦY CHUYẾN -->
<div class="modal fade" id="cancelRideModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/customer/rides" method="post" id="cancelRideForm">
                <input type="hidden" name="action" value="cancelBeforeAccept">
                <input type="hidden" name="rideCode" id="crRideCode">
                <input type="hidden" name="refundDestination" value="WALLET">

                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold text-danger">
                        <i class="ri-close-circle-line me-1"></i>Hủy chuyến <span id="crRideLabel"></span>
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body small d-grid gap-3">
                    <div class="p-2 px-3 rounded-3 bg-light text-dark">
                        <div class="text-secondary" style="font-size: 0.74rem;">Tuyến đường</div>
                        <div class="fw-semibold" id="crRouteText">--</div>
                    </div>

                    <!-- KHỐI THÔNG BÁO HOÀN TIỀN (CHỈ HIỆN VỚI ĐƠN ĐÃ THANH TOÁN ONLINE) -->
                    <div id="crRefundBox" class="alert alert-success rounded-3 mb-0 d-none">
                        <div class="fw-bold mb-1">
                            <i class="ri-wallet-3-line me-1"></i>Hoàn 100% trực tiếp về Ví XanhDi:
                            <span id="crPaidAmt">0đ</span>
                        </div>
                        <div style="font-size: 0.76rem;">
                            Do chuyến đã được thanh toán trước, hệ thống sẽ hoàn 100% ngay lập tức vào Ví XanhDi của bạn sau khi xác nhận hủy.
                        </div>
                    </div>

                    <!-- KHỐI CẢNH BÁO TIỀN MẶT (KHÔNG HOÀN VÍ) -->
                    <div id="crCashNoticeBox" class="alert alert-warning rounded-3 mb-0 d-none">
                        <div class="fw-bold mb-1">
                            <i class="ri-information-line me-1"></i>Đơn thanh toán tiền mặt — KHÔNG hoàn ví
                        </div>
                        <div style="font-size: 0.76rem;">
                            Bạn chưa thanh toán trước cho chuyến này nên khi hủy hệ thống chỉ chuyển trạng thái sang <strong>Đã hủy</strong> và không cộng tiền vào Ví XanhDi.
                        </div>
                    </div>

                    <div>
                        <label class="form-label fw-semibold">Lý do hủy chuyến <span class="text-danger">*</span></label>
                        <input type="text" name="cancelReason" id="crCancelReason" class="form-control form-control-sm"
                               placeholder="VD: Thay đổi giờ đi / Đổi điểm đón" required>
                    </div>
                </div>

                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-eco-outline btn-sm" data-bs-dismiss="modal">Giữ chuyến</button>
                    <button type="button" id="btnNextCancelConfirm" class="btn btn-danger btn-sm">Tiếp tục hủy chuyến</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL 2: XÁC NHẬN LẦN CUỐI TRƯỚC KHI HỦY CHUYẾN -->
<div class="modal fade" id="finalCancelConfirmModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <div class="modal-body text-center p-4">
                <div class="text-danger fs-2 mb-2"><i class="ri-error-warning-fill"></i></div>
                <h6 class="fw-bold mb-2">Xác nhận hủy chuyến?</h6>
                <p class="small text-secondary mb-3" id="finalCancelSummaryText"></p>
                <div class="d-flex justify-content-center gap-2">
                    <button type="button" class="btn btn-light border btn-sm px-3" id="btnBackToCancelModal">Quay lại</button>
                    <button type="button" class="btn btn-danger btn-sm px-3 fw-semibold" id="btnExecuteCancelRide">Xác nhận hủy</button>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
(function () {
    const cancelModalEl = document.getElementById('cancelRideModal');
    const finalCancelModalEl = document.getElementById('finalCancelConfirmModal');
    const rateModalEl = document.getElementById('rateDriverModal');

    const cancelModal = bootstrap.Modal.getOrCreateInstance(cancelModalEl);
    const finalCancelModal = bootstrap.Modal.getOrCreateInstance(finalCancelModalEl);
    const rateModal = bootstrap.Modal.getOrCreateInstance(rateModalEl);

    const cancelForm = document.getElementById('cancelRideForm');
    const reasonInput = document.getElementById('crCancelReason');
    const finalSummaryEl = document.getElementById('finalCancelSummaryText');
    const btnExecuteCancel = document.getElementById('btnExecuteCancelRide');

    let currentCancelMeta = { code: '', online: false, paidAmt: 0 };

    document.querySelectorAll('.js-open-cancel-modal').forEach(function (btn) {
        btn.addEventListener('click', function () {
            const code = btn.dataset.code || '';
            const online = btn.dataset.online === '1';
            const paidAmt = Number(btn.dataset.paidAmount || 0);
            const route = btn.dataset.route || '--';

            currentCancelMeta = { code: code, online: online, paidAmt: paidAmt };

            document.getElementById('crRideCode').value = code;
            document.getElementById('crRideLabel').textContent = '#' + code;
            document.getElementById('crRouteText').textContent = route;
            document.getElementById('crPaidAmt').textContent = paidAmt.toLocaleString('vi-VN') + 'đ';
            reasonInput.value = '';

            document.getElementById('crRefundBox').classList.toggle('d-none', !(online && paidAmt > 0));
            document.getElementById('crCashNoticeBox').classList.toggle('d-none', online && paidAmt > 0);

            cancelModal.show();
        });
    });

    document.getElementById('btnNextCancelConfirm').addEventListener('click', function () {
        if (!reasonInput.value.trim()) {
            reasonInput.focus();
            reasonInput.reportValidity();
            return;
        }
        const refundMsg = (currentCancelMeta.online && currentCancelMeta.paidAmt > 0)
            ? ('Hoàn 100% (' + currentCancelMeta.paidAmt.toLocaleString('vi-VN') + 'đ) trực tiếp về Ví XanhDi.')
            : 'Chuyến thanh toán tiền mặt sẽ không phát sinh hoàn ví.';

        finalSummaryEl.innerHTML = 'Bạn chắc chắn muốn hủy chuyến <strong>#' + currentCancelMeta.code + '</strong>?<br>' + refundMsg;
        cancelModal.hide();
        finalCancelModal.show();
    });

    document.getElementById('btnBackToCancelModal').addEventListener('click', function () {
        finalCancelModal.hide();
        cancelModal.show();
    });

    btnExecuteCancel.addEventListener('click', function () {
        btnExecuteCancel.disabled = true;
        btnExecuteCancel.textContent = 'Đang hủy...';
        cancelForm.submit();
    });

    document.querySelectorAll('.js-open-rate-modal').forEach(function (btn) {
        btn.addEventListener('click', function () {
            document.getElementById('rdRideCode').value = btn.dataset.code || '';
            document.getElementById('rdDriverName').textContent = btn.dataset.driverName || '';
            rateModal.show();
        });
    });

    (function initRideRefundCd() {
        const els = document.querySelectorAll('.ride-refund-cd');
        if (!els.length) return;
        const timer = setInterval(function () {
            let reload = false;
            els.forEach(function (el) {
                let s = parseInt(el.dataset.seconds || '0', 10);
                if (s > 0) {
                    s--;
                    el.dataset.seconds = s;
                    el.textContent = 'Đang chuyển hoàn (còn ' + s + 's)...';
                } else {
                    reload = true;
                }
            });
            if (reload) {
                clearInterval(timer);
                setTimeout(function () { window.location.reload(); }, 1000);
            }
        }, 1000);
    })();
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />