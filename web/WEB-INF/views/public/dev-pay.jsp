<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>XanhDi Dev Sandbox • Cổng Chuyển Khoản Ảo</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/remixicon@4.2.0/fonts/remixicon.css" rel="stylesheet">
    <style>
        body { background: #0f172a; min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 16px; }
        .dev-phone { max-width: 420px; width: 100%; background: #fff; border-radius: 24px; overflow: hidden; box-shadow: 0 24px 60px rgba(0,0,0,0.45); }
        .dev-header { background: linear-gradient(135deg, #a50064 0%, #d82d8b 100%); color: #fff; padding: 20px; }
    </style>
</head>
<body>
<div class="dev-phone">
    <div class="dev-header">
        <div class="d-flex justify-content-between align-items-center mb-2">
            <span class="badge bg-white text-dark fw-bold">SANDBOX DEV MODE</span>
            <span class="small opacity-75"><i class="ri-shield-keyhole-line me-1"></i>HMAC-SHA256</span>
        </div>
        <h5 class="fw-bold mb-0">Cổng Thanh Toán Ảo XanhDi</h5>
        <div class="small opacity-75">Mô phỏng ứng dụng Ngân hàng / Ví điện tử Dev</div>
    </div>

    <div class="p-4">
        <c:choose>
            <c:when test="${empty paySession}">
                <div class="text-center py-4">
                    <i class="ri-error-warning-line text-danger fs-1"></i>
                    <h6 class="fw-bold mt-2">Không tìm thấy phiên giao dịch</h6>
                    <p class="small text-secondary mb-0">Mã QR không tồn tại hoặc server vừa khởi động lại.</p>
                </div>
            </c:when>

            <c:when test="${paySession.status == 'PAID'}">
                <div class="text-center py-3">
                    <div class="rounded-circle bg-success-subtle text-success d-inline-flex align-items-center justify-content-center mb-3" style="width: 68px; height: 68px;">
                        <i class="ri-checkbox-circle-fill fs-1"></i>
                    </div>
                    <h5 class="fw-bold text-success">Đã gửi xác nhận thành công!</h5>
                    <p class="small text-secondary mb-3"><c:out value="${paySession.resultMessage}" /></p>
                    <div class="p-3 rounded-3 bg-light small text-start mb-3">
                        <div>Mã GD: <strong><c:out value="${paySession.paymentCode}" /></strong></div>
                        <div>Số tiền: <strong class="text-success"><fmt:formatNumber value="${paySession.amount}" type="number" groupingUsed="true" />đ</strong></div>
                        <div>Webhook IPN: <span class="badge bg-success">200 OK • Đã xác thực</span></div>
                    </div>
                    <div class="small text-muted">Trang XanhDi trên trình duyệt chính sẽ tự động hoàn tất trong 1–2 giây. Bạn có thể đóng tab này.</div>
                </div>
            </c:when>

            <c:when test="${paySession.status == 'CANCELLED' || paySession.status == 'EXPIRED'}">
                <div class="text-center py-3">
                    <i class="ri-close-circle-fill text-danger fs-1"></i>
                    <h5 class="fw-bold text-danger mt-2">Giao dịch đã ${paySession.status == 'EXPIRED' ? 'hết hạn' : 'bị hủy'}</h5>
                    <p class="small text-secondary mb-0"><c:out value="${paySession.resultMessage}" /></p>
                </div>
            </c:when>

            <c:otherwise>
                <c:if test="${not empty devError}">
                    <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3"><c:out value="${devError}" /></div>
                </c:if>

                <div class="p-3 rounded-3 mb-3 small" style="background: #f8fafc; border: 1px solid #e2e8f0;">
                    <div class="text-secondary mb-1">Tài khoản test ảo đang chọn</div>
                    <div class="fw-bold text-dark"><i class="ri-bank-card-fill text-primary me-1"></i>VIETCOMBANK SANDBOX • 9999 8888 6666</div>
                    <div class="text-success fw-semibold">Số dư ảo khả dụng: 50.000.000đ</div>
                </div>

                <div class="border rounded-3 p-3 mb-3 small">
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Mã giao dịch:</span>
                        <strong><c:out value="${paySession.paymentCode}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Người thực hiện:</span>
                        <strong><c:out value="${paySession.userName}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Nội dung:</span>
                        <strong class="text-end" style="max-width: 60%;"><c:out value="${paySession.description}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between pt-2 border-top align-items-baseline">
                        <span class="fw-bold text-dark">Số tiền giao dịch:</span>
                        <strong class="fs-4 text-danger"><fmt:formatNumber value="${paySession.amount}" type="number" groupingUsed="true" />đ</strong>
                    </div>
                </div>

                <form action="${ctx}/dev-pay" method="post" class="d-grid gap-2 mb-2">
                    <input type="hidden" name="paymentCode" value="${paySession.paymentCode}">
                    <input type="hidden" name="action" value="APPROVE">
                    <input type="hidden" name="signature" value="${approveSig}">

                    <div>
                        <label class="small fw-semibold mb-1">Nhập mã PIN xác thực ảo (mặc định: <code>123456</code>)</label>
                        <input type="password" name="pin" class="form-control text-center fw-bold fs-5" value="123456" maxlength="6" required>
                    </div>
                    <button type="submit" class="btn btn-success py-2 fw-bold mt-2">
                        <i class="ri-send-plane-fill me-1"></i>Xác nhận chuyển khoản (Gửi Webhook)
                    </button>
                </form>

                <form action="${ctx}/dev-pay" method="post" class="d-grid">
                    <input type="hidden" name="paymentCode" value="${paySession.paymentCode}">
                    <input type="hidden" name="action" value="CANCEL">
                    <input type="hidden" name="signature" value="${cancelSig}">
                    <button type="submit" class="btn btn-outline-danger btn-sm py-2">Hủy giao dịch này</button>
                </form>
            </c:otherwise>
        </c:choose>
    </div>
</div>
</body>
</html>