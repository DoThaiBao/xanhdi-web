<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Ví điện tử XanhDi" scope="request" />
<c:set var="activeTab" value="${param.tab == 'withdraw' ? 'withdraw' : 'topup'}" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<style>
    .wallet-mode-tabs .nav-link {
        border-radius: 999px;
        font-weight: 600;
        padding: 0.55rem 1.35rem;
        color: #475569;
        border: 1px solid var(--border-soft);
        background: #ffffff;
    }
    .wallet-mode-tabs .nav-link.active {
        background: var(--eco-primary);
        color: #ffffff;
        border-color: var(--eco-primary);
    }
</style>

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-wallet-3-fill text-success"></i> Tài chính cá nhân</span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Ví điện tử XanhDi</h1>
        </div>
        <c:choose>
            <c:when test="${sessionScope.currentUser.role == 'OWNER'}">
                <a href="${ctx}/owner/dashboard" class="btn btn-eco-outline btn-sm">
                    <i class="ri-key-2-line me-1"></i>Kênh Chủ xe
                </a>
            </c:when>
            <c:when test="${sessionScope.currentUser.role == 'DRIVER'}">
                <a href="${ctx}/driver/waiting-rides" class="btn btn-eco-outline btn-sm">
                    <i class="ri-steering-2-line me-1"></i>Kênh Tài xế
                </a>
            </c:when>
            <c:otherwise>
                <a href="${ctx}/home" class="btn btn-eco-outline btn-sm">
                    <i class="ri-home-4-line me-1"></i>Về trang chủ
                </a>
            </c:otherwise>
        </c:choose>
    </div>

    <c:if test="${param.msg == 'topup_ok'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4"><i class="ri-checkbox-circle-fill me-1"></i>Nạp tiền vào Ví XanhDi qua QR ZaloPay thành công!</div>
    </c:if>
    <c:if test="${param.msg == 'withdraw_pending'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-4"><i class="ri-time-line me-1"></i>Đã tạo lệnh rút tiền — trạng thái hiện tại: <strong>Đang phê duyệt rút tiền</strong>.</div>
    </c:if>
    <c:if test="${param.msg == 'withdraw_transferred'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4"><i class="ri-checkbox-circle-fill me-1"></i>Phê duyệt thành công — <strong>Đã chuyển về thành công</strong>!</div>
    </c:if>
    <c:if test="${param.msg == 'released_24h'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4"><i class="ri-shield-check-fill me-1"></i>Đã giải ngân các khoản hết hạn 24h vào Ví chính!</div>
    </c:if>
    <c:if test="${param.msg == 'insufficient'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4"><i class="ri-error-warning-fill me-1"></i>Số dư khả dụng không đủ để thực hiện rút tiền.</div>
    </c:if>
    <c:if test="${param.msg == 'pin_format'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4"><i class="ri-error-warning-fill me-1"></i>Mật khẩu rút tiền phải gồm đúng 6 chữ số.</div>
    </c:if>
    <c:if test="${param.msg == 'pin_wrong'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4"><i class="ri-error-warning-fill me-1"></i>Mật khẩu rút tiền 6 số không chính xác.</div>
    </c:if>
    <c:if test="${param.msg == 'bank_missing'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4"><i class="ri-error-warning-fill me-1"></i>Vui lòng chọn ngân hàng, nhập tên chủ thẻ và số tài khoản hợp lệ.</div>
    </c:if>
    <c:if test="${param.msg == 'invalid_amount'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4"><i class="ri-error-warning-fill me-1"></i>Số tiền giao dịch tối thiểu là 50.000.</div>
    </c:if>

    <c:if test="${pendingBalance > 0}">
        <div class="alert alert-warning rounded-4 p-3 mb-4 small d-flex flex-wrap justify-content-between align-items-center gap-2">
            <div>
                <i class="ri-lock-2-line me-1"></i>
                Bạn đang có <strong><fmt:formatNumber value="${pendingBalance}" type="number" groupingUsed="true" />đ</strong> nằm trong
                <strong>Ngăn Tạm giữ an toàn 24h XanhDi</strong> (chưa cộng vào Ví chính).
            </div>
            <a href="#escrowSection" class="btn btn-warning btn-sm fw-semibold">Xem chi tiết tạm giữ</a>
        </div>
    </c:if>

    <!-- 2 THẺ SỐ DƯ -->
    <div class="row g-3 mb-4">
        <div class="col-md-6">
            <div class="bg-white border rounded-4 p-4 shadow-sm h-100" style="border-color: #C2F0DC !important;">
                <div class="small text-secondary mb-1">Số dư khả dụng (Ví chính)</div>
                <div class="fs-2 fw-bold ${availableBalance < 0 ? 'text-danger' : 'text-success'}">
                    <fmt:formatNumber value="${availableBalance}" type="number" groupingUsed="true" />đ
                </div>
                <div class="small text-secondary mt-1">Có thể dùng để thanh toán thuê xe, đặt tài xế hoặc rút tiền.</div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="bg-white border rounded-4 p-4 shadow-sm h-100" style="border-color: #FDE68A !important;">
                <div class="small text-secondary mb-1">Ngăn Tạm giữ an toàn (Escrow 24h)</div>
                <div class="fs-2 fw-bold text-warning-emphasis">
                    <fmt:formatNumber value="${pendingBalance}" type="number" groupingUsed="true" />đ
                </div>
                <div class="small text-secondary mt-1">Tự động giải ngân về Ví chính sau 24 giờ kể từ khi hoàn thành chuyến.</div>
            </div>
        </div>
    </div>

    <!-- DANH SÁCH KHOẢN TẠM GIỮ 24H -->
    <c:if test="${not empty activeHolds}">
        <div id="escrowSection" class="bg-white border rounded-4 p-4 shadow-sm mb-4" style="border-color: #FDE68A !important;">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <div>
                    <h6 class="fw-bold mb-0 text-warning-emphasis">
                        <i class="ri-time-line me-1"></i>Các khoản đang tạm giữ an toàn (Chính sách giữ 24 giờ)
                    </h6>
                    <div class="small text-secondary">Tiền tự động chuyển về Ví chính khi đến mốc mở khóa.</div>
                </div>
                <form action="${ctx}/wallet" method="post" class="m-0"
                      data-confirm-title="Mô phỏng qua 24 giờ?"
                      data-confirm-msg="Tua nhanh thời gian qua 24h để kiểm tra giải ngân tự động về Ví chính?">
                    <input type="hidden" name="action" value="demoRelease24h">
                    <button type="submit" class="btn btn-eco-outline btn-sm">
                        <i class="ri-fast-forward-line me-1"></i>Test qua 24h
                    </button>
                </form>
            </div>
            <div class="d-grid gap-2 small">
                <c:forEach var="h" items="${activeHolds}">
                    <div class="p-3 rounded-3 d-flex flex-wrap justify-content-between align-items-center gap-2"
                         style="background: #FFFBEB; border: 1px solid #FDE68A;">
                        <div>
                            <strong>#<c:out value="${h.orderCode}" /></strong> • <c:out value="${h.description}" />
                            <div class="text-secondary" style="font-size: 0.78rem;">
                                Vị trí: <strong><c:out value="${h.holdLocation}" /></strong> • <c:out value="${h.remainingTimeText}" />
                            </div>
                        </div>
                        <strong class="text-success fs-6">+<fmt:formatNumber value="${h.amount}" type="number" groupingUsed="true" />đ</strong>
                    </div>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <!-- KHU VỰC NẠP / RÚT GỌN GÀNG CHUYỂN TAB -->
    <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 pb-3 mb-4 border-bottom">
            <h5 class="fw-bold mb-0" style="color: var(--eco-dark);">Giao dịch Nạp &amp; Rút tiền</h5>
            <ul class="nav wallet-mode-tabs gap-2" role="tablist">
                <li class="nav-item">
                    <button type="button" id="tabBtnTopup" class="nav-link ${activeTab == 'topup' ? 'active' : ''}" data-no-loader>
                        <i class="ri-qr-scan-2-line me-1"></i>Nạp tiền
                    </button>
                </li>
                <li class="nav-item">
                    <button type="button" id="tabBtnWithdraw" class="nav-link ${activeTab == 'withdraw' ? 'active' : ''}" data-no-loader>
                        <i class="ri-bank-card-line me-1"></i>Rút tiền
                    </button>
                </li>
            </ul>
        </div>

        <!-- PANEL NẠP TIỀN -->
        <div id="panelTopup" class="${activeTab == 'topup' ? '' : 'd-none'}">
            <form id="topupQrForm" class="d-grid gap-3" style="max-width: 520px;" data-no-loader>
                <div>
                    <label class="form-label small fw-semibold">Số tiền muốn nạp qua QR ZaloPay (tối thiểu 50.000đ)</label>
                    <input type="number" id="topupAmountInput" class="form-control" value="500000" min="50000" max="50000000" step="10000" required>
                </div>
                <div class="d-flex flex-wrap gap-2">
                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill quick-topup-btn" data-val="200000">200.000đ</button>
                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill quick-topup-btn" data-val="500000">500.000đ</button>
                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill quick-topup-btn" data-val="1000000">1.000.000đ</button>
                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill quick-topup-btn" data-val="2000000">2.000.000đ</button>
                </div>
                <button type="submit" class="btn btn-primary fw-semibold py-2">
                    <i class="ri-qr-scan-2-line me-1"></i>Tạo mã QR ZaloPay để nạp ví
                </button>
            </form>
        </div>

        <!-- PANEL RÚT TIỀN -->
        <div id="panelWithdraw" class="${activeTab == 'withdraw' ? '' : 'd-none'}">
            <form action="${ctx}/wallet" method="post" id="withdrawSubmitForm" class="d-grid gap-3" style="max-width: 560px;"
                  data-confirm-title="Xác nhận gửi lệnh rút tiền"
                  data-confirm-msg="Yêu cầu sẽ được lưu ở trạng thái Đang phê duyệt rút tiền. Bạn chắc chắn muốn gửi?"
                  data-confirm-btn="Gửi yêu cầu rút">
                <input type="hidden" name="action" value="withdraw">
                <input type="hidden" name="editBank" id="editBankFlag" value="${hasSavedBank ? '0' : '1'}">

                <div>
                    <label class="form-label small fw-semibold">Số tiền rút</label>
                    <input type="text" name="amount" id="withdrawAmountInput" class="form-control fw-semibold"
                           placeholder="VD: 200000" inputmode="numeric" required>
                    <div class="small text-secondary mt-1">
                        Hiển thị định dạng: <strong id="withdrawAmountFormatted" class="text-dark">0</strong>đ
                    </div>
                    <div class="d-flex flex-wrap gap-2 mt-2">
                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill quick-wd-btn" data-val="200000">200.000</button>
                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill quick-wd-btn" data-val="500000">500.000</button>
                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill quick-wd-btn" data-val="1000000">1.000.000</button>
                    </div>
                </div>

                <!-- NẾU ĐÃ LƯU THÔNG TIN NGÂN HÀNG Ở CSDL -> HIỆN THẺ ĐÃ LƯU + NÚT ĐỔI -->
                <c:if test="${hasSavedBank}">
                    <div id="savedBankCard" class="p-3 rounded-3 border bg-light d-flex justify-content-between align-items-center gap-2">
                        <div class="small">
                            <div class="fw-bold text-dark"><c:out value="${savedBank.bankName}" /></div>
                            <div class="text-secondary">STK: <strong><c:out value="${savedBank.accountNumber}" /></strong> • Chủ thẻ: <strong><c:out value="${savedBank.accountHolder}" /></strong></div>
                        </div>
                        <button type="button" id="toggleChangeBankBtn" class="btn btn-sm btn-outline-primary" data-no-loader>
                            Đổi tài khoản
                        </button>
                    </div>
                </c:if>

                <!-- FORM NHẬP NGÂN HÀNG (HIỆN MẶC ĐỊNH KHI CHƯA CÓ TRONG CSDL, HOẶC KHI BẤM ĐỔI TÀI KHOẢN) -->
                <div id="bankInputFields" class="${hasSavedBank ? 'd-none' : ''} d-grid gap-3 p-3 rounded-3 border bg-light bg-opacity-50">
                    <div>
                        <label class="form-label small fw-semibold">Ngân hàng</label>
                        <select name="bankName" id="withdrawBankSelect" class="form-select" ${hasSavedBank ? '' : 'required'}>
                            <option value="">-- Chọn ngân hàng --</option>
                            <option value="Vietcombank" ${savedBank.bankName == 'Vietcombank' ? 'selected' : ''}>Vietcombank (VCB)</option>
                            <option value="MB Bank" ${savedBank.bankName == 'MB Bank' ? 'selected' : ''}>MB Bank</option>
                            <option value="Techcombank" ${savedBank.bankName == 'Techcombank' ? 'selected' : ''}>Techcombank (TCB)</option>
                            <option value="ACB" ${savedBank.bankName == 'ACB' ? 'selected' : ''}>ACB</option>
                            <option value="VPBank" ${savedBank.bankName == 'VPBank' ? 'selected' : ''}>VPBank</option>
                            <option value="BIDV" ${savedBank.bankName == 'BIDV' ? 'selected' : ''}>BIDV</option>
                            <option value="Agribank" ${savedBank.bankName == 'Agribank' ? 'selected' : ''}>Agribank</option>
                            <option value="TPBank" ${savedBank.bankName == 'TPBank' ? 'selected' : ''}>TPBank</option>
                            <option value="Sacombank" ${savedBank.bankName == 'Sacombank' ? 'selected' : ''}>Sacombank</option>
                            <option value="VIB" ${savedBank.bankName == 'VIB' ? 'selected' : ''}>VIB</option>
                        </select>
                    </div>
                    <div class="row g-2">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Tên chủ thẻ</label>
                            <input type="text" name="accountHolder" id="withdrawHolderInput" class="form-control text-uppercase"
                                   value="<c:out value='${savedBank.accountHolder}' />" placeholder="NGUYEN VAN A" ${hasSavedBank ? '' : 'required'}>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Số tài khoản</label>
                            <input type="text" name="accountNumber" id="withdrawAccNumInput" class="form-control"
                                   value="<c:out value='${savedBank.accountNumber}' />" placeholder="Nhập số tài khoản" inputmode="numeric" ${hasSavedBank ? '' : 'required'}>
                        </div>
                    </div>
                </div>

                <!-- MẬT KHẨU RÚT TIỀN 6 CHỮ SỐ (KHÔNG PHẢI OTP) -->
                <div>
                    <label class="form-label small fw-semibold">
                        Mật khẩu rút tiền (6 chữ số)
                    </label>
                    <input type="password" name="withdrawPin" id="withdrawPinInput" class="form-control"
                           maxlength="6" minlength="6" pattern="[0-9]{6}" inputmode="numeric"
                           placeholder="${hasSavedBank ? 'Nhập mật khẩu 6 số đã thiết lập' : 'Tạo mật khẩu rút tiền gồm 6 chữ số'}" required>
                    <div class="form-text small">
                        ${hasSavedBank ? 'Nhập đúng mật khẩu 6 chữ số của bạn để xác nhận rút tiền.' : 'Lần đầu rút tiền: mật khẩu 6 chữ số bạn nhập sẽ được lưu làm mật khẩu rút tiền của bạn.'}
                    </div>
                </div>

                <button type="submit" class="btn btn-eco fw-semibold py-2" ${availableBalance < 50000 ? 'disabled' : ''}>
                    <i class="ri-send-plane-line me-1"></i>Gửi yêu cầu rút tiền
                </button>
            </form>
        </div>
    </div>

    <!-- DANH SÁCH LỆNH RÚT TIỀN & TRẠNG THÁI PHÊ DUYỆT -->
    <c:if test="${not empty withdrawRequests}">
        <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
            <h5 class="fw-bold mb-3" style="color: var(--eco-dark);">
                <i class="ri-file-list-3-line text-success me-1"></i>Lệnh rút tiền của bạn
            </h5>
            <div class="table-responsive">
                <table class="table table-sm table-hover align-middle small mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Mã lệnh</th>
                            <th>Ngân hàng &amp; STK</th>
                            <th class="text-end">Số tiền</th>
                            <th>Trạng thái</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="wr" items="${withdrawRequests}">
                            <tr>
                                <td><strong><c:out value="${wr.reqCode}" /></strong><div class="text-secondary" style="font-size: 0.72rem;"><c:out value="${wr.createdAtText}" /></div></td>
                                <td>
                                    <div class="fw-semibold"><c:out value="${wr.bankName}" /> • <c:out value="${wr.accountNumber}" /></div>
                                    <div class="text-secondary" style="font-size: 0.74rem;"><c:out value="${wr.accountHolder}" /></div>
                                </td>
                                <td class="text-end fw-bold text-danger">-<fmt:formatNumber value="${wr.amount}" type="number" groupingUsed="true" />đ</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${wr.status == 'APPROVED'}">
                                            <span class="badge bg-success-subtle text-success"><c:out value="${wr.statusLabel}" /></span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-warning-subtle text-warning-emphasis"><c:out value="${wr.statusLabel}" /></span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="text-end">
                                    <c:if test="${wr.status == 'PENDING_APPROVAL'}">
                                        <form action="${ctx}/wallet" method="post" class="d-inline m-0"
                                              data-confirm-title="Phê duyệt lệnh rút tiền?"
                                              data-confirm-msg="Xác nhận phê duyệt và chuyển trạng thái sang Đã chuyển về thành công?"
                                              data-confirm-btn="Phê duyệt">
                                            <input type="hidden" name="action" value="approveWithdraw">
                                            <input type="hidden" name="reqCode" value="${wr.reqCode}">
                                            <button type="submit" class="btn btn-eco btn-sm py-1 px-2">Phê duyệt chuyển</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${wr.status == 'APPROVED'}">
                                        <span class="text-success small fw-semibold"><i class="ri-check-double-line"></i> Đã chuyển về thành công</span>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </c:if>

    <!-- LỊCH SỬ GIAO DỊCH -->
    <div class="bg-white border rounded-4 p-4 shadow-sm">
        <h5 class="fw-bold mb-3" style="color: var(--eco-dark);">
            <i class="ri-history-line text-success me-1"></i>Lịch sử giao dịch ví
        </h5>
        <div class="table-responsive">
            <table class="table table-sm table-hover align-middle small mb-0">
                <thead class="table-light">
                    <tr>
                        <th>Thời gian</th>
                        <th>Loại</th>
                        <th>Nội dung</th>
                        <th class="text-end">Số tiền</th>
                        <th class="text-end">Số dư ví chính sau GD</th>
                    </tr>
                </thead>
                <tbody>
                    <c:if test="${empty transactions}">
                        <tr><td colspan="5" class="text-center text-secondary py-3">Chưa có giao dịch nào.</td></tr>
                    </c:if>
                    <c:forEach var="tx" items="${transactions}">
                        <tr>
                            <td class="text-secondary"><c:out value="${tx.createdAt}" /></td>
                            <td>
                                <c:choose>
                                    <c:when test="${tx.type == 'ESCROW_IN'}">
                                        <span class="badge bg-warning-subtle text-warning-emphasis">Vào ngăn tạm giữ</span>
                                    </c:when>
                                    <c:when test="${tx.type == 'ESCROW_RELEASE'}">
                                        <span class="badge bg-success-subtle text-success">Giải ngân 24h</span>
                                    </c:when>
                                    <c:when test="${tx.type == 'TOPUP'}">
                                        <span class="badge bg-primary-subtle text-primary">Nạp ví</span>
                                    </c:when>
                                    <c:when test="${tx.type == 'REFUND'}">
                                        <span class="badge bg-info-subtle text-info-emphasis">Hoàn tiền</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-light text-dark border"><c:out value="${tx.type}" /></span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td><c:out value="${tx.description}" /></td>
                            <td class="text-end fw-bold ${tx.amount >= 0 ? 'text-success' : 'text-danger'}">
                                ${tx.amount >= 0 ? '+' : ''}<fmt:formatNumber value="${tx.amount}" type="number" groupingUsed="true" />đ
                            </td>
                            <td class="text-end"><fmt:formatNumber value="${tx.balanceAfter}" type="number" groupingUsed="true" />đ</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</main>

<script>
(function () {
    const tabBtnTopup = document.getElementById("tabBtnTopup");
    const tabBtnWithdraw = document.getElementById("tabBtnWithdraw");
    const panelTopup = document.getElementById("panelTopup");
    const panelWithdraw = document.getElementById("panelWithdraw");

    function switchWalletTab(mode) {
        const isWithdraw = mode === "withdraw";
        if (tabBtnTopup) tabBtnTopup.classList.toggle("active", !isWithdraw);
        if (tabBtnWithdraw) tabBtnWithdraw.classList.toggle("active", isWithdraw);
        if (panelTopup) panelTopup.classList.toggle("d-none", isWithdraw);
        if (panelWithdraw) panelWithdraw.classList.toggle("d-none", !isWithdraw);
    }

    if (tabBtnTopup) tabBtnTopup.addEventListener("click", function () { switchWalletTab("topup"); });
    if (tabBtnWithdraw) tabBtnWithdraw.addEventListener("click", function () { switchWalletTab("withdraw"); });

    // Nạp tiền nhanh + QR ZaloPay
    const topupAmountInput = document.getElementById("topupAmountInput");
    document.querySelectorAll(".quick-topup-btn").forEach(function (btn) {
        btn.addEventListener("click", function () {
            if (topupAmountInput) topupAmountInput.value = btn.dataset.val;
        });
    });

    const topupForm = document.getElementById("topupQrForm");
    if (topupForm) {
        topupForm.addEventListener("submit", function (e) {
            e.preventDefault();
            const amt = parseInt(topupAmountInput.value, 10) || 0;
            if (amt < 50000 || amt > 50000000) {
                alert("Số tiền nạp qua ZaloPay phải từ 50.000đ đến 50.000.000đ.");
                return;
            }
            if (typeof window.openXanhDiQrGateway !== "function") {
                alert("Chưa nạp được Cổng QR ZaloPay. Hãy bấm Ctrl + F5.");
                return;
            }
            window.openXanhDiQrGateway({
                type: "TOPUP",
                amount: String(amt),
                returnTo: "${param.returnTo}"
            });
        });
    }

    // Rút tiền: định dạng số tiền (VD: 200000 -> 200.000) & đổi tài khoản ngân hàng khi cần
    const wdAmountInput = document.getElementById("withdrawAmountInput");
    const wdAmountFormatted = document.getElementById("withdrawAmountFormatted");

    function updateWithdrawPreview() {
        if (!wdAmountInput || !wdAmountFormatted) return;
        const digits = wdAmountInput.value.replace(/[^0-9]/g, "");
        const num = digits ? parseInt(digits, 10) : 0;
        wdAmountFormatted.textContent = num.toLocaleString("vi-VN");
    }

    if (wdAmountInput) {
        wdAmountInput.addEventListener("input", updateWithdrawPreview);
        updateWithdrawPreview();
    }

    document.querySelectorAll(".quick-wd-btn").forEach(function (btn) {
        btn.addEventListener("click", function () {
            if (wdAmountInput) {
                wdAmountInput.value = btn.dataset.val;
                updateWithdrawPreview();
            }
        });
    });

    const changeBankBtn = document.getElementById("toggleChangeBankBtn");
    const bankFieldsBox = document.getElementById("bankInputFields");
    const editBankFlag = document.getElementById("editBankFlag");
    if (changeBankBtn && bankFieldsBox && editBankFlag) {
        changeBankBtn.addEventListener("click", function () {
            const isHidden = bankFieldsBox.classList.contains("d-none");
            bankFieldsBox.classList.toggle("d-none", !isHidden);
            editBankFlag.value = isHidden ? "1" : "0";
            changeBankBtn.textContent = isHidden ? "Giữ tài khoản cũ" : "Đổi tài khoản";
            document.querySelectorAll("#bankInputFields input, #bankInputFields select").forEach(function (el) {
                el.required = isHidden;
            });
        });
    }
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />