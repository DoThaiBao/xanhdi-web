<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="user" value="${sessionScope.currentUser}" />
<c:set var="pageTitle" value="Ví điện tử XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-wallet-3-line text-success"></i> Ví điện tử XanhDi</span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Quản lý số dư &amp; Nạp / Rút qua Cổng QR API</h1>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <c:if test="${pendingBalance > 0}">
                <form action="${ctx}/wallet" method="post" class="d-inline"
                      data-confirm-title="Mô phỏng qua 24 giờ (Demo)"
                      data-confirm-msg="Tua nhanh thời gian qua 24h để chuyển các khoản đang khóa về Ví chính khả dụng?">
                    <input type="hidden" name="action" value="demoRelease24h">
                    <button type="submit" class="btn btn-outline-success btn-sm">
                        <i class="ri-fast-forward-line me-1"></i>Demo giải ngân 24h ngay
                    </button>
                </form>
            </c:if>
            <a href="${ctx}/cars" class="btn btn-eco-outline btn-sm">Thuê xe ngay</a>
        </div>
    </div>

    <c:if test="${param.msg == 'topup_ok'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã nhận xác nhận Webhook và nạp tiền vào Ví XanhDi thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'withdraw_ok'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã xác thực QR và xử lý lệnh rút tiền về tài khoản ngân hàng thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'released_24h'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã mô phỏng hoàn tất mốc 24h và chuyển tiền tạm giữ sang số dư khả dụng!
        </div>
    </c:if>
    <c:if test="${param.msg == 'insufficient'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3">
            <i class="ri-error-warning-fill me-1"></i>Số dư khả dụng không đủ để thực hiện lệnh rút tiền này.
        </div>
    </c:if>
    <c:if test="${param.msg == 'invalid'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3">
            <i class="ri-information-line me-1"></i>Vui lòng nhập số tiền hợp lệ (tối thiểu 50.000đ).
        </div>
    </c:if>

    <!-- 2 NGĂN TIỀN: KHẢ DỤNG & TẠM GIỮ ESCROW -->
    <div class="row g-3 mb-4">
        <div class="col-md-6">
            <div class="p-4 rounded-4 text-white h-100" style="background: linear-gradient(135deg, var(--eco-dark) 0%, #0A5C44 100%);">
                <div class="small opacity-75 mb-1">Số dư khả dụng (Ví chính)</div>
                <div class="fs-2 fw-bold mb-2">
                    <fmt:formatNumber value="${availableBalance}" type="number" groupingUsed="true" />đ
                </div>
                <div class="small opacity-75">
                    Chủ ví: <strong><c:out value="${user.fullName}" /></strong> • SĐT: <c:out value="${user.phone}" />
                </div>
                <c:if test="${availableBalance < 0}">
                    <div class="mt-2 badge bg-danger">Đang có công nợ phí sàn cần nạp bù</div>
                </c:if>
            </div>
        </div>

        <div class="col-md-6">
            <div class="bg-white border rounded-4 p-4 h-100 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="small text-secondary mb-1">Số dư tạm giữ an toàn (Escrow 24h)</div>
                <div class="fs-2 fw-bold text-success mb-2">
                    <fmt:formatNumber value="${pendingBalance}" type="number" groupingUsed="true" />đ
                </div>
                <div class="small text-secondary">
                    Tiền đơn thuê đang tạm giữ/khóa an toàn 24h trước khi tự động giải ngân về số dư khả dụng.
                </div>
            </div>
        </div>
    </div>

    <!-- NẠP TIỀN & RÚT TIỀN QUA CỔNG QR SANDBOX API -->
    <div class="row g-4 mb-4">
        <!-- NẠP TIỀN -->
        <div class="col-lg-6">
            <div class="bg-white border rounded-4 p-4 h-100 shadow-sm d-flex flex-column justify-content-between" style="border-color: var(--border-soft) !important;">
                <div>
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="fw-bold mb-0" style="color: var(--eco-dark);">
                            <i class="ri-qr-code-line text-success me-1"></i>Nạp tiền vào ví qua Cổng QR API
                        </h6>
                        <span class="badge bg-success-subtle text-success rounded-pill">Webhook tự động</span>
                    </div>

                    <form id="topupQrForm" class="d-grid gap-3" data-no-loader>
                        <input type="hidden" id="topupReturnTo" value="<c:out value='${param.returnTo}' />">
                        <div class="eco-input-group">
                            <label class="small fw-semibold mb-1">Số tiền cần nạp (tối thiểu 50.000đ)</label>
                            <input type="number" id="topupAmountInput" class="form-control"
                                   value="1000000" min="50000" step="50000" required>
                        </div>

                        <div class="d-flex flex-wrap gap-2">
                            <button type="button" class="btn btn-outline-secondary btn-sm btn-quick-topup" data-val="500000">500.000đ</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm btn-quick-topup" data-val="1000000">1.000.000đ</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm btn-quick-topup" data-val="2000000">2.000.000đ</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm btn-quick-topup" data-val="5000000">5.000.000đ</button>
                        </div>

                        <div class="p-3 rounded-3 small text-secondary" style="background: #F4FBF7; border: 1px dashed var(--eco-primary);">
                            <i class="ri-shield-check-line text-success me-1"></i>
                            Bấm nút bên dưới để tạo mã QR nạp tiền riêng. Sau khi bạn quét QR (hoặc mở Cổng Dev Test) và chuyển khoản bằng tài khoản ảo, số dư sẽ tự động cộng ngay lập tức.
                        </div>

                        <button type="submit" class="btn btn-eco py-2">
                            <i class="ri-qr-code-line me-1"></i>Tạo mã QR nạp tiền (Dev Sandbox)
                        </button>
                    </form>
                </div>
            </div>
        </div>

        <!-- RÚT TIỀN -->
        <div class="col-lg-6">
            <div class="bg-white border rounded-4 p-4 h-100 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold mb-0" style="color: var(--eco-dark);">
                        <i class="ri-qr-scan-2-line text-primary me-1"></i>Rút tiền về Ngân hàng qua Cổng QR API
                    </h6>
                    <span class="badge bg-primary-subtle text-primary rounded-pill">Xác thực HMAC</span>
                </div>

                <form id="withdrawQrForm" class="d-grid gap-3" data-no-loader>
                    <div class="row g-2">
                        <div class="col-sm-6">
                            <div class="eco-input-group">
                                <label class="small fw-semibold mb-1">Số tiền rút (tối thiểu 50.000đ)</label>
                                <input type="number" id="withdrawAmountInput" class="form-control"
                                       value="200000" min="50000" step="50000" required>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="eco-input-group">
                                <label class="small fw-semibold mb-1">Ngân hàng nhận</label>
                                <input type="text" id="withdrawBankInput" class="form-control"
                                       value="Vietcombank" placeholder="VD: Vietcombank, MB, Techcombank" required>
                            </div>
                        </div>
                    </div>

                    <div class="row g-2">
                        <div class="col-sm-6">
                            <div class="eco-input-group">
                                <label class="small fw-semibold mb-1">Số tài khoản nhận</label>
                                <input type="text" id="withdrawAccNumInput" class="form-control"
                                       value="0123456789" placeholder="Nhập số tài khoản" required>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="eco-input-group">
                                <label class="small fw-semibold mb-1">Chủ tài khoản nhận</label>
                                <input type="text" id="withdrawHolderInput" class="form-control"
                                       value="${user.fullName}" placeholder="Tên chủ tài khoản" required>
                            </div>
                        </div>
                    </div>

                    <div class="p-3 rounded-3 small text-secondary" style="background: #F0F9FF; border: 1px dashed #0284C7;">
                        <i class="ri-information-line text-primary me-1"></i>
                        Hạn mức rút tối đa: <strong class="text-dark"><fmt:formatNumber value="${availableBalance > 0 ? availableBalance : 0}" type="number" groupingUsed="true" />đ</strong>.
                        Lệnh rút chỉ thực hiện sau khi bạn xác nhận mã QR lệnh chi trên Cổng Dev.
                    </div>

                    <button type="submit" class="btn btn-eco-outline py-2" ${availableBalance < 50000 ? 'disabled' : ''}>
                        <i class="ri-qr-code-line me-1"></i>Tạo mã QR lệnh rút tiền (Dev Sandbox)
                    </button>
                </form>
            </div>
        </div>
    </div>

    <!-- DANH SÁCH KHOẢN ĐANG TẠM GIỮ / KHÓA 24H -->
    <c:if test="${not empty activeHolds}">
        <div class="bg-white border rounded-4 p-4 shadow-sm mb-4" style="border-color: var(--border-soft) !important;">
            <h6 class="fw-bold mb-3" style="color: var(--eco-dark);">
                <i class="ri-shield-check-line text-success me-1"></i>Danh sách khoản tiền đang giữ an toàn / khóa 24h
            </h6>
            <div class="table-responsive">
                <table class="table table-hover align-middle small mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Mã giữ</th>
                            <th>Mã đơn</th>
                            <th>Trạng thái</th>
                            <th>Mốc mở khóa</th>
                            <th>Mô tả</th>
                            <th class="text-end">Số tiền</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="h" items="${activeHolds}">
                            <tr>
                                <td class="fw-semibold"><c:out value="${h.holdId}" /></td>
                                <td>#<c:out value="${h.orderCode}" /></td>
                                <td><span class="badge bg-warning-subtle text-warning-emphasis"><c:out value="${h.statusLabel}" /></span></td>
                                <td><c:out value="${h.unlockAtFormatted}" /></td>
                                <td><c:out value="${h.description}" /></td>
                                <td class="text-end fw-bold text-success">
                                    <fmt:formatNumber value="${h.amount}" type="number" groupingUsed="true" />đ
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </c:if>

    <!-- SỔ CÁI BIẾN ĐỘNG SỐ DƯ -->
    <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
        <h6 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-history-line text-success me-1"></i>Lịch sử biến động số dư</h6>
        <div class="table-responsive">
            <table class="table table-hover align-middle small mb-0">
                <thead class="table-light">
                    <tr>
                        <th>Mã GD</th>
                        <th>Thời gian</th>
                        <th>Loại giao dịch</th>
                        <th>Nội dung</th>
                        <th class="text-end">Biến động</th>
                        <th class="text-end">Số dư sau GD</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="tx" items="${transactions}">
                        <tr>
                            <td class="fw-semibold text-secondary"><c:out value="${tx.txCode}" /></td>
                            <td><c:out value="${tx.createdAt}" /></td>
                            <td><span class="badge bg-light text-dark border"><c:out value="${tx.typeLabel}" /></span></td>
                            <td><c:out value="${tx.description}" /></td>
                            <td class="text-end fw-bold ${tx.amount >= 0 ? 'text-success' : 'text-danger'}">
                                ${tx.amount >= 0 ? '+' : ''}<fmt:formatNumber value="${tx.amount}" type="number" groupingUsed="true" />đ
                            </td>
                            <td class="text-end fw-semibold">
                                <fmt:formatNumber value="${tx.balanceAfter}" type="number" groupingUsed="true" />đ
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</main>

<script>
(function () {
    const availBalance = Number("${availableBalance}") || 0;

    document.querySelectorAll(".btn-quick-topup").forEach(btn => {
        btn.addEventListener("click", () => {
            const input = document.getElementById("topupAmountInput");
            if (input) input.value = btn.dataset.val;
        });
    });

    const topupForm = document.getElementById("topupQrForm");
    if (topupForm) {
        topupForm.addEventListener("submit", function (e) {
            e.preventDefault();
            const amount = parseInt(document.getElementById("topupAmountInput").value, 10) || 0;
            if (amount < 50000) {
                alert("Số tiền nạp tối thiểu là 50.000đ.");
                return;
            }
            if (typeof window.openXanhDiQrGateway !== "function") {
                alert("Chưa nạp được Cổng QR Sandbox trong footer.jsp.");
                return;
            }
            window.openXanhDiQrGateway({
                type: "TOPUP",
                amount: String(amount),
                returnTo: document.getElementById("topupReturnTo").value || ""
            });
        });
    }

    const withdrawForm = document.getElementById("withdrawQrForm");
    if (withdrawForm) {
        withdrawForm.addEventListener("submit", function (e) {
            e.preventDefault();
            const amount = parseInt(document.getElementById("withdrawAmountInput").value, 10) || 0;
            if (amount < 50000) {
                alert("Số tiền rút tối thiểu là 50.000đ.");
                return;
            }
            if (amount > availBalance) {
                alert("Số dư khả dụng hiện tại không đủ để rút số tiền này.");
                return;
            }
            if (typeof window.openXanhDiQrGateway !== "function") {
                alert("Chưa nạp được Cổng QR Sandbox trong footer.jsp.");
                return;
            }
            window.openXanhDiQrGateway({
                type: "WITHDRAW",
                amount: String(amount),
                bankName: document.getElementById("withdrawBankInput").value.trim(),
                accountNumber: document.getElementById("withdrawAccNumInput").value.trim(),
                accountHolder: document.getElementById("withdrawHolderInput").value.trim()
            });
        });
    }
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" /> 