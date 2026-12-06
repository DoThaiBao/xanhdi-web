<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Hóa đơn ${invoice.invoiceCode} - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="row justify-content-center">
        <div class="col-lg-9">
            <c:if test="${param.created == '1'}">
                <div class="alert alert-success py-2 px-3 small rounded-3 mb-3 d-print-none">
                    <i class="ri-checkbox-circle-fill me-1"></i>Đơn thuê <strong>#<c:out value="${order.orderCode}" /></strong> đã được ghi nhận và xuất chứng từ <strong><c:out value="${invoice.invoiceCode}" /></strong>.
                </div>
            </c:if>

            <div class="service-tile p-4 p-md-5">
                <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 pb-4 mb-4 border-bottom" style="border-color: var(--border-soft) !important;">
                    <div>
                        <span class="eco-pill mb-2"><i class="ri-bill-line text-success"></i> Biên lai &amp; Bảng kê giao dịch XanhDi</span>
                        <h1 class="h4 fw-bold mb-1" style="color: var(--eco-dark);">Mã chứng từ: <c:out value="${invoice.invoiceCode}" /></h1>
                        <div class="small text-secondary">Mã đơn: <strong>#<c:out value="${invoice.orderCode}" /></strong> • Ngày lập: <strong><c:out value="${invoice.issuedAt}" /></strong></div>
                    </div>
                    <div class="text-md-end">
                        <span class="badge rounded-pill bg-success-subtle text-success px-3 py-2 mb-2 d-inline-block"><c:out value="${invoice.status}" /></span>
                        <div class="d-print-none d-flex gap-2">
                            <button type="button" class="btn btn-eco-outline btn-sm" onclick="window.print()"><i class="ri-printer-line me-1"></i>In / Lưu PDF</button>
                            <a href="${ctx}/customer/rentals" class="btn btn-eco btn-sm">Danh sách đơn</a>
                        </div>
                    </div>
                </div>

                <!-- Thông tin các bên liên quan -->
                <div class="row g-3 small mb-4">
                    <div class="col-md-4">
                        <div class="p-3 rounded-3 bg-light h-100">
                            <div class="fw-bold text-secondary text-uppercase mb-1" style="font-size:0.72rem;">Khách thuê</div>
                            <div><strong><c:out value="${invoice.customerName}" /></strong></div>
                            <div>SĐT: <c:out value="${invoice.customerPhone}" /></div>
                            <div>CCCD: <c:out value="${order.customerIdNumber}" /> • GPLX: <c:out value="${order.customerLicenseNo}" /></div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="p-3 rounded-3 bg-light h-100">
                            <div class="fw-bold text-secondary text-uppercase mb-1" style="font-size:0.72rem;">Chủ xe &amp; Phương tiện</div>
                            <div><strong><c:out value="${invoice.ownerName}" /></strong> (<c:out value="${invoice.ownerPhone}" />)</div>
                            <div>Xe: <strong><c:out value="${invoice.carName}" /></strong></div>
                            <div>Biển số: <strong><c:out value="${invoice.licensePlate}" /></strong></div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="p-3 rounded-3 bg-light h-100">
                            <div class="fw-bold text-secondary text-uppercase mb-1" style="font-size:0.72rem;">Thanh toán &amp; Đối soát</div>
                            <div>Đợt: <strong><c:out value="${invoice.paymentStageLabel}" /></strong></div>
                            <div>Hình thức: <strong><c:out value="${invoice.paymentMethodLabel}" /></strong></div>
                            <div>Giá trị đối soát chủ xe: <strong class="text-success"><fmt:formatNumber value="${invoice.ownerNetAmount}" type="number" groupingUsed="true" />đ</strong></div>
                        </div>
                    </div>
                </div>

                <!-- Bảng chi tiết minh bạch -->
                <div class="table-responsive mb-4">
                    <table class="table table-bordered small mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Hạng mục</th>
                                <th class="text-end">Số tiền</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td>Giá thuê cơ bản (<c:out value="${invoice.scheduleText}" />)</td>
                                <td class="text-end"><fmt:formatNumber value="${invoice.baseAmount}" type="number" groupingUsed="true" />đ</td>
                            </tr>
                            <tr>
                                <td>Ưu đãi xe điện EV (nếu áp dụng)</td>
                                <td class="text-end text-success">-<fmt:formatNumber value="${invoice.discountAmount}" type="number" groupingUsed="true" />đ</td>
                            </tr>
                            <c:if test="${invoice.voucherDiscount > 0}">
                                <tr>
                                    <td>Mã giảm giá <strong class="text-success"><c:out value="${invoice.voucherCode}" /></strong> (XanhDi trợ giá 100%)</td>
                                    <td class="text-end text-success">-<fmt:formatNumber value="${invoice.voucherDiscount}" type="number" groupingUsed="true" />đ</td>
                                </tr>
                            </c:if>
                            <tr>
                                <td class="text-secondary">Phí sàn XanhDi (10% — khấu trừ vào đối soát Chủ xe)</td>
                                <td class="text-end text-secondary"><fmt:formatNumber value="${invoice.platformFee}" type="number" groupingUsed="true" />đ</td>
                            </tr>
                            <tr>
                                <td>Bảo hiểm vật chất chuyến đi</td>
                                <td class="text-end"><fmt:formatNumber value="${invoice.insuranceAmount}" type="number" groupingUsed="true" />đ</td>
                            </tr>
                            <tr>
                                <td>Phí giao xe tận nơi</td>
                                <td class="text-end"><fmt:formatNumber value="${invoice.deliveryFee}" type="number" groupingUsed="true" />đ</td>
                            </tr>
                            <tr class="fw-bold">
                                <td>Tổng giá trị đơn thuê</td>
                                <td class="text-end"><fmt:formatNumber value="${invoice.totalOrderAmount}" type="number" groupingUsed="true" />đ</td>
                            </tr>
                            <tr class="table-success">
                                <td>Đã ghi nhận ở đợt này (<c:out value="${invoice.paymentStageLabel}" />)</td>
                                <td class="text-end fw-bold"><fmt:formatNumber value="${invoice.paidThisTime}" type="number" groupingUsed="true" />đ</td>
                            </tr>
                            <tr>
                                <td>Tổng đã thanh toán trên đơn / Số dư còn lại</td>
                                <td class="text-end">
                                    Đã trả: <strong class="text-success"><fmt:formatNumber value="${invoice.totalPaidSoFar}" type="number" groupingUsed="true" />đ</strong> •
                                    Còn lại: <strong class="text-danger"><fmt:formatNumber value="${invoice.remainingAmount}" type="number" groupingUsed="true" />đ</strong>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <div class="p-3 rounded-3 small text-secondary" style="background: #f8fafc; border: 1px solid var(--border-soft);">
                    <strong>Ghi chú minh bạch:</strong> <c:out value="${invoice.note}" />
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />