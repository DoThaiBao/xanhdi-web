<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đơn thuê tự lái & Hóa đơn - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-key-2-line text-success"></i> Quản lý chuyến thuê</span>
            <h2 class="fw-bold fs-3 mb-0" style="color: var(--eco-dark);">Đơn thuê tự lái &amp; Hóa đơn</h2>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/wallet" class="btn btn-eco-outline btn-sm">
                <i class="ri-wallet-3-line me-1"></i>Ví: <strong><fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ</strong>
            </a>
            <a href="${ctx}/cars" class="btn btn-eco btn-sm"><i class="ri-add-line me-1"></i>Đặt thêm xe</a>
        </div>
    </div>

    <c:if test="${param.cancelled == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã hủy đơn thành công và gửi thông báo cho chủ xe. Quy trình hoàn tiền (nếu có) đang được xử lý tự động bên dưới.
        </div>
    </c:if>
    <c:if test="${param.cancelled == '0'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3">
            <i class="ri-information-line me-1"></i>Không thể tự hủy đơn vì chủ xe đã xác nhận lịch. Vui lòng liên hệ hỗ trợ nếu cần thay đổi.
        </div>
    </c:if>

    <c:if test="${empty orders}">
        <div class="service-tile text-center py-5">
            <p class="text-secondary mb-3">Bạn chưa có đơn thuê xe tự lái nào.</p>
            <a href="${ctx}/cars" class="btn btn-eco">Khám phá xe ngay</a>
        </div>
    </c:if>

    <div class="d-grid gap-3">
        <c:forEach var="o" items="${orders}">
            <div class="service-tile p-4">
                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 pb-3 mb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                    <div>
                        <span class="fw-bold text-success me-2">#<c:out value="${o.orderCode}" /></span>
                        <strong class="fs-6"><c:out value="${o.carName}" /></strong>
                        <span class="text-secondary small ms-2">(<c:out value="${o.licensePlate}" />)</span>
                        <div class="small text-secondary mt-1">
                            Lịch thuê: <strong><c:out value="${o.startTimeFormatted}" /></strong> &rarr; <strong><c:out value="${o.endTimeFormatted}" /></strong> (${o.rentalDays} ngày) • Chủ xe: <strong><c:out value="${o.ownerName}" /></strong>
                        </div>
                    </div>
                    <span class="badge rounded-pill ${o.status == 'CANCELLED' || o.status == 'REJECTED' ? 'bg-danger-subtle text-danger' : (o.status == 'PENDING_OWNER' ? 'bg-warning-subtle text-warning-emphasis' : 'bg-success-subtle text-success')} px-3 py-2">
                        <c:out value="${o.statusLabel}" />
                    </span>
                </div>

                <div class="row g-3 align-items-center small">
                    <div class="col-md-7">
                        <div>Hình thức thanh toán: <strong><c:out value="${o.paymentPlanLabel}" /></strong></div>
                        <div>
                            Tổng đơn: <strong><fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true" />đ</strong> •
                            Đã thanh toán: <strong class="text-success"><fmt:formatNumber value="${o.paidAmount}" type="number" groupingUsed="true" />đ</strong> •
                            Còn lại: <strong class="text-danger"><fmt:formatNumber value="${o.remainingAmount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="mt-2 d-flex flex-wrap gap-2">
                            <c:forEach var="inv" items="${o.invoices}">
                                <a href="${ctx}/invoice?code=${inv.invoiceCode}" class="btn btn-eco-outline btn-sm py-1 px-2">
                                    <i class="ri-file-text-line me-1"></i>Hóa đơn <c:out value="${inv.invoiceCode}" /> (<c:out value="${inv.status}" />)
                                </a>
                            </c:forEach>
                        </div>
                    </div>

                    <div class="col-md-5 text-md-end">
                        <c:choose>
                            <c:when test="${o.status == 'PENDING_OWNER'}">
                                <div class="d-flex flex-column align-items-md-end gap-2">
                                    <span class="small text-secondary">Chủ xe chưa xác nhận — bạn có thể đổi ý hủy miễn phí</span>
                                    <button type="button" class="btn btn-outline-danger btn-sm"
                                            data-bs-toggle="modal" data-bs-target="#cancelOrderModal"
                                            onclick="openCancelModal('${o.orderCode}', '<c:out value="${o.carName}" />', ${o.paidAmount})">
                                        <i class="ri-close-circle-line me-1"></i>Hủy đơn &amp; Hoàn tiền
                                    </button>
                                </div>
                            </c:when>

                            <c:when test="${o.status == 'CANCELLED' && o.cancelledBy == 'OWNER'}">
                                <div class="p-3 rounded-3 small text-start" style="background: #FEF2F2; border: 1px solid #FECACA;">
                                    <div class="fw-bold text-danger mb-1">
                                        <i class="ri-close-circle-fill me-1"></i>Xe đặt đã bị Chủ xe hủy
                                    </div>
                                    <div class="text-secondary" style="font-size: 0.78rem;">
                                        <strong>Lý do:</strong> <c:out value="${o.cancelReason}" />
                                    </div>
                                    <c:if test="${o.refundStatus == 'REFUNDED'}">
                                        <div class="text-success fw-semibold mt-1" style="font-size: 0.78rem;">
                                            <i class="ri-checkbox-circle-fill me-1"></i>Đã hoàn 100% (<fmt:formatNumber value="${o.refundAmount}" type="number" groupingUsed="true" />đ) về Ví XanhDi.
                                        </div>
                                    </c:if>
                                </div>
                            </c:when>

                            <c:when test="${o.status == 'CANCELLED' && o.refundStatus != 'NONE'}">
                                <div class="p-3 rounded-3 small text-start"
                                     style="background: ${o.refundStatus == 'REFUNDED' ? '#F0FDF4' : '#FFFBEB'}; border: 1px solid ${o.refundStatus == 'REFUNDED' ? '#BBF7D0' : '#FDE68A'};">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <strong class="${o.refundStatus == 'REFUNDED' ? 'text-success' : 'text-warning-emphasis'}">
                                            <i class="ri-${o.refundStatus == 'REFUNDED' ? 'checkbox-circle-fill' : 'loader-4-line'} me-1"></i>
                                            <c:out value="${o.refundStatusLabel}" />
                                        </strong>
                                        <strong><fmt:formatNumber value="${o.refundAmount}" type="number" groupingUsed="true" />đ</strong>
                                    </div>
                                    <div class="text-secondary" style="font-size: 0.76rem;">
                                        Nơi nhận: <strong><c:out value="${o.refundDestinationLabel}" /></strong><br>
                                        <c:choose>
                                            <c:when test="${o.refundStatus == 'PROCESSING'}">
                                                <span class="refund-countdown fw-semibold text-warning-emphasis"
                                                      data-seconds="${o.refundRemainingSeconds}">
                                                    Đang chuyển hoàn (còn ${o.refundRemainingSeconds}s)...
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-success fw-semibold">Tiền đã hoàn 100%. Bạn có thể đặt xe khác ngay!</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </c:when>

                            <c:when test="${o.remainingAmount > 0 && o.status != 'REJECTED' && o.status != 'CANCELLED'}">
                                <div class="p-2 px-3 rounded-3 small d-inline-block text-start" style="background: #FFFBEB; border: 1px solid #FDE68A; color: #92400E;">
                                    <i class="ri-shield-user-line me-1"></i>
                                    Phần còn lại (<strong><fmt:formatNumber value="${o.remainingAmount}" type="number" groupingUsed="true" />đ</strong>) thanh toán khi nhận xe.<br>
                                    <span class="opacity-75">Chỉ <strong>Chủ xe</strong> mới có quyền xác nhận đã nhận đủ tiền.</span>
                                </div>
                            </c:when>

                            <c:when test="${o.status == 'IN_PROGRESS'}">
                                <span class="badge bg-info-subtle text-info-emphasis px-3 py-2 rounded-pill">
                                    <i class="ri-steering-2-line me-1"></i>Đang trong chuyến thuê (Chủ xe xác nhận khi trả xe)
                                </span>
                            </c:when>
                        </c:choose>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</main>

<!-- MODAL HỦY ĐƠN CỦA KHÁCH HÀNG -->
<div class="modal fade" id="cancelOrderModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/customer/rentals" method="post" id="cancelOrderForm">
                <input type="hidden" name="action" value="cancelBeforeApprove">
                <input type="hidden" name="orderCode" id="cancelOrderCode">
                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold text-danger">
                        <i class="ri-close-circle-line me-1"></i>Hủy đơn <span id="cancelOrderLabel"></span>
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body small d-grid gap-3">
                    <div class="p-3 rounded-3" style="background: var(--eco-bg);">
                        Xe: <strong id="cancelCarName"></strong><br>
                        Số tiền đã thanh toán sẽ được hoàn 100%: <strong class="text-success" id="cancelPaidAmount">0đ</strong>
                    </div>

                    <div id="refundDestWrap">
                        <label class="form-label fw-semibold">Chọn nơi nhận tiền hoàn *</label>
                        <select name="refundDestination" class="form-select form-select-sm">
                            <option value="WALLET">Ví điện tử XanhDi (Nhanh nhất ~15 giây — dùng đặt ngay xe khác)</option>
                            <option value="BANK">Tài khoản Ngân hàng (Đối soát chuyển hoàn ~60 giây)</option>
                        </select>
                    </div>

                    <div>
                        <label class="form-label fw-semibold">Lý do thay đổi quyết định</label>
                        <input type="text" name="cancelReason" class="form-control form-control-sm"
                               placeholder="VD: Đổi sang dòng xe điện khác / Thay đổi lịch trình" required>
                    </div>
                </div>
                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-eco-outline btn-sm" data-bs-dismiss="modal">Giữ lại đơn</button>
                    <button type="submit" class="btn btn-danger btn-sm">Xác nhận hủy &amp; Hoàn tiền</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function openCancelModal(orderCode, carName, paidAmount) {
        document.getElementById('cancelOrderCode').value = orderCode;
        document.getElementById('cancelOrderLabel').textContent = '#' + orderCode;
        document.getElementById('cancelCarName').textContent = carName;
        document.getElementById('cancelPaidAmount').textContent = Number(paidAmount || 0).toLocaleString('vi-VN') + 'đ';
        document.getElementById('refundDestWrap').classList.toggle('d-none', Number(paidAmount || 0) <= 0);
    }

    (function initRefundCountdowns() {
        const els = document.querySelectorAll('.refund-countdown');
        if (!els.length) return;

        const timer = setInterval(() => {
            let needReload = false;
            els.forEach(el => {
                let sec = parseInt(el.dataset.seconds || '0', 10);
                if (sec > 0) {
                    sec--;
                    el.dataset.seconds = sec;
                    el.textContent = 'Đang chuyển hoàn theo quy trình (còn ' + sec + 's)...';
                } else {
                    el.textContent = 'Đang cập nhật số dư Ví...';
                    needReload = true;
                }
            });
            if (needReload) {
                clearInterval(timer);
                setTimeout(() => window.location.reload(), 1000);
            }
        }, 1000);
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />