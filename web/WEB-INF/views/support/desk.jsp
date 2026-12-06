<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="staff" value="${sessionScope.currentUser}" />
<c:set var="isClosed" value="${activeTicket != null && (activeTicket.status == 'CLOSED' || activeTicket.status == 'RESOLVED')}" />
<c:set var="pageTitle" value="Bàn Hỗ trợ CSKH - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <!-- THANH TIÊU ĐỀ + CÔNG TẮC HOẠT ĐỘNG / KHÔNG HOẠT ĐỘNG -->
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
        <div>
            <span class="eco-pill mb-2">
                <i class="ri-customer-service-2-line text-success"></i>
                Nhân viên CSKH: <strong><c:out value="${staff.fullName}" /></strong> (<c:out value="${staff.staffCode}" />)
            </span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Bàn Tiếp nhận &amp; Hỗ trợ Khách hàng</h1>
        </div>

        <div class="d-flex flex-wrap align-items-center gap-2">
            <!-- NÚT CHỌN HOẠT ĐỘNG / KHÔNG HOẠT ĐỘNG -->
            <form action="${ctx}/support/desk" method="post" class="m-0 d-flex align-items-center gap-1 bg-white border rounded-pill p-1 shadow-sm">
                <input type="hidden" name="action" value="toggleOnline">
                <c:if test="${viewAll}"><input type="hidden" name="scope" value="all"></c:if>
                <button type="submit" name="online" value="1"
                        class="btn btn-sm rounded-pill px-3 ${staff.online ? 'btn-success fw-semibold' : 'btn-light text-secondary'}">
                    <i class="ri-radio-button-line me-1"></i>Đang hoạt động
                </button>
                <button type="submit" name="online" value="0"
                        class="btn btn-sm rounded-pill px-3 ${!staff.online ? 'btn-secondary fw-semibold' : 'btn-light text-secondary'}">
                    <i class="ri-moon-line me-1"></i>Không hoạt động
                </button>
            </form>

            <a href="${ctx}/support/desk" class="btn btn-sm ${!viewAll ? 'btn-eco' : 'btn-eco-outline'}">Phiên của tôi</a>
            <a href="${ctx}/support/desk?scope=all" class="btn btn-sm ${viewAll ? 'btn-eco' : 'btn-eco-outline'}">Tất cả phiên</a>
        </div>
    </div>

    <!-- THÔNG BÁO THAO TÁC -->
    <c:if test="${param.msg == 'online'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3"><i class="ri-checkbox-circle-fill me-1"></i>Bạn đã chuyển sang trạng thái <strong>Đang hoạt động</strong>. Hệ thống sẽ chia khách mới và bạn có thể nhận khách từ hàng đợi.</div>
    </c:if>
    <c:if test="${param.msg == 'offline'}">
        <div class="alert alert-secondary py-2 px-3 small rounded-3 mb-3"><i class="ri-moon-fill me-1"></i>Bạn đang ở trạng thái <strong>Không hoạt động (Tạm nghỉ)</strong>. Hệ thống sẽ không phân bổ thêm khách mới cho bạn.</div>
    </c:if>
    <c:if test="${param.msg == 'must_online'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3"><i class="ri-alert-fill me-1"></i>Vui lòng bật trạng thái <strong>Đang hoạt động</strong> trước khi nhận khách từ hàng đợi.</div>
    </c:if>
    <c:if test="${param.msg == 'claimed'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3"><i class="ri-user-received-2-fill me-1"></i>Bạn đã tiếp nhận khách từ hàng đợi thành công!</div>
    </c:if>
    <c:if test="${param.msg == 'already_claimed'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3"><i class="ri-information-fill me-1"></i>Khách này vừa được nhân viên CSKH khác tiếp nhận trước đó.</div>
    </c:if>
    <c:if test="${param.msg == 'closed'}">
        <div class="alert alert-info py-2 px-3 small rounded-3 mb-3"><i class="ri-lock-2-fill me-1"></i>Đã kết thúc phiên chat và tự động đóng khung trò chuyện phía khách hàng.</div>
    </c:if>

    <!-- BẢNG THỐNG KÊ HOẠT ĐỘNG & ĐÁNH GIÁ KPI CÁ NHÂN -->
    <section id="kpiSection" class="mb-4">
        <div class="row g-3">
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                    <div class="d-flex justify-content-between align-items-center mb-1">
                        <span class="small text-secondary">Hỗ trợ trong Tháng / Quý</span>
                        <i class="ri-calendar-check-line text-success fs-5"></i>
                    </div>
                    <div class="fs-4 fw-bold text-dark">
                        ${staffStats.monthCount} <span class="fs-6 fw-normal text-secondary">/ ${staffStats.quarterCount} phiên</span>
                    </div>
                    <div class="text-secondary mt-1" style="font-size: 0.75rem;">
                        Chỉ tiêu tháng: <strong>${staffStats.monthCount}/${staffStats.monthlyTarget}</strong> phiên
                    </div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                    <div class="d-flex justify-content-between align-items-center mb-1">
                        <span class="small text-secondary">Tổng kết nối tiếp nhận</span>
                        <i class="ri-links-line text-primary fs-5"></i>
                    </div>
                    <div class="fs-4 fw-bold text-primary">
                        ${staffStats.totalConnections} <span class="fs-6 fw-normal text-secondary">kết nối</span>
                    </div>
                    <div class="text-secondary mt-1" style="font-size: 0.75rem;">
                        Đã xong: <strong class="text-success">${staffStats.resolvedCount}</strong> • Đang mở: <strong class="text-warning-emphasis">${staffStats.openCount}</strong> • Tin nhắn: <strong>${staffStats.totalReplies}</strong>
                    </div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                    <div class="d-flex justify-content-between align-items-center mb-1">
                        <span class="small text-secondary">Hoạt động chat (Hôm nay / TB ngày)</span>
                        <i class="ri-time-line text-success fs-5"></i>
                    </div>
                    <div class="fs-4 fw-bold text-dark">
                        ${staffStats.todayHours}h <span class="fs-6 fw-normal text-secondary">/ TB ${staffStats.avgDailyHours}h/ngày</span>
                    </div>
                    <div class="text-secondary mt-1" style="font-size: 0.75rem;">
                        Hôm nay: <strong>${staffStats.todayMinutes} phút</strong> • Số ngày trực: <strong>${staffStats.activeDaysInMonth} ngày</strong>
                    </div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="small text-secondary">Đánh giá KPI hiện tại</span>
                        <span class="badge rounded-pill ${staffStats.kpiBadgeClass}"><c:out value="${staffStats.kpiStatus}" /></span>
                    </div>
                    <div class="fw-bold text-success mb-1">Tỷ lệ hoàn thành: ${staffStats.resolutionRate}%</div>
                    <div class="text-secondary" style="font-size: 0.74rem; line-height: 1.4;">
                        <c:out value="${staffStats.kpiAdvice}" />
                    </div>
                </div>
            </div>
        </div>
    </section>

    <div class="row g-4">
        <!-- CỘT TRÁI: HÀNG ĐỢI KHÁCH ĐANG CHỜ + DANH SÁCH PHIÊN CỦA TÔI -->
        <div class="col-lg-4 d-flex flex-column gap-3">
            <!-- 1. HÀNG ĐỢI KHÁCH ĐANG CHỜ (NHÂN VIÊN CHỦ ĐỘNG CHỌN GIẢI QUYẾT) -->
            <div class="bg-white border rounded-4 p-3 shadow-sm" style="border-color: ${not empty waitingQueue ? '#F59E0B' : 'var(--border-soft)'} !important;">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <h6 class="fw-bold mb-0 text-warning-emphasis">
                        <i class="ri-hourglass-2-fill me-1"></i>Hàng đợi khách chờ (${waitingQueue.size()})
                    </h6>
                    <a href="${ctx}/support/desk${viewAll ? '?scope=all' : ''}" class="btn btn-light btn-sm py-0 px-2" title="Làm mới hàng đợi">
                        <i class="ri-refresh-line"></i>
                    </a>
                </div>
                <c:choose>
                    <c:when test="${empty waitingQueue}">
                        <div class="small text-secondary py-2 text-center">Hiện không có khách nào đang chờ trong hàng đợi.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="d-grid gap-2" style="max-height: 220px; overflow-y: auto;">
                            <c:forEach var="w" items="${waitingQueue}" varStatus="st">
                                <div class="p-2 rounded-3 border bg-warning-subtle bg-opacity-25 small">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <strong class="text-dark">#${st.index + 1} • <c:out value="${w.customerName}" /></strong>
                                        <span class="text-secondary" style="font-size: 0.72rem;">${w.createdAt}</span>
                                    </div>
                                    <div class="text-secondary text-truncate my-1" style="font-size: 0.75rem;"><c:out value="${w.content}" /></div>
                                    <form action="${ctx}/support/desk" method="post" class="m-0">
                                        <input type="hidden" name="action" value="claimTicket">
                                        <input type="hidden" name="ticketCode" value="${w.ticketCode}">
                                        <c:if test="${viewAll}"><input type="hidden" name="scope" value="all"></c:if>
                                        <button type="submit" class="btn btn-eco btn-sm w-100 py-1" ${!staff.online ? 'disabled title="Hãy bật Đang hoạt động để nhận khách"' : ''}>
                                            <i class="ri-hand-heart-line me-1"></i>Nhận hỗ trợ khách này ngay
                                        </button>
                                    </form>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- 2. DANH SÁCH PHIÊN ĐANG PHỤ TRÁCH -->
            <div class="bg-white border rounded-4 p-3 shadow-sm">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold mb-0">Phiên đã tiếp nhận (${tickets.size()})</h6>
                </div>
                <c:choose>
                    <c:when test="${empty tickets}">
                        <div class="text-center py-4 small text-secondary">Chưa có phiên chat nào được gán cho bạn.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="d-grid gap-2" style="max-height: 360px; overflow-y: auto;">
                            <c:forEach var="t" items="${tickets}">
                                <a href="${ctx}/support/desk?ticket=${t.ticketCode}${viewAll ? '&scope=all' : ''}"
                                   class="p-3 rounded-3 border text-decoration-none d-block ${activeTicket != null && activeTicket.ticketCode == t.ticketCode ? 'border-success bg-success-subtle bg-opacity-10' : 'bg-light'}">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <strong class="text-dark small"><c:out value="${t.customerName}" /></strong>
                                        <span class="badge rounded-pill ${t.status == 'RESOLVED' || t.status == 'CLOSED' ? 'bg-secondary' : 'bg-success'}" style="font-size: 0.68rem;">
                                            <c:out value="${t.statusLabel}" />
                                        </span>
                                    </div>
                                    <div class="text-secondary" style="font-size: 0.76rem;">
                                        Mã: <strong>${t.ticketCode}</strong> • NV: <strong class="text-success">${not empty t.assignedStaffCode ? t.assignedStaffCode : 'Chờ nhận'}</strong>
                                    </div>
                                    <div class="text-secondary mt-1" style="font-size: 0.72rem;">Cập nhật: ${t.updatedAt}</div>
                                </a>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- CỘT PHẢI: KHUNG CHAT REALTIME WEBSOCKET + NÚT KẾT THÚC PHIÊN -->
        <div class="col-lg-8">
            <div class="bg-white border rounded-4 p-4 shadow-sm d-flex flex-column" style="min-height: 580px;">
                <c:choose>
                    <c:when test="${activeTicket == null}">
                        <div class="m-auto text-center text-secondary">
                            <i class="ri-chat-smile-3-line fs-1 text-success"></i>
                            <p class="mt-2 mb-0">Chọn một phiên hỗ trợ hoặc nhận khách từ hàng đợi bên trái để bắt đầu.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pb-3 mb-3 border-bottom">
                            <div>
                                <div class="d-flex align-items-center gap-2">
                                    <h5 class="fw-bold mb-0">
                                        <c:out value="${activeTicket.customerName}" />
                                        <span class="small fw-normal text-secondary">(${activeTicket.ticketCode})</span>
                                    </h5>
                                    <c:choose>
                                        <c:when test="${isClosed}">
                                            <span class="badge bg-secondary rounded-pill" style="font-size: 0.7rem;">Phiên đã kết thúc</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span id="wsStatusBadge" class="badge bg-warning-subtle text-warning-emphasis rounded-pill" style="font-size: 0.7rem;">Đang kết nối...</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="small text-secondary mt-1">
                                    SĐT: <strong><c:out value="${not empty activeTicket.customerPhone ? activeTicket.customerPhone : 'Khách vãng lai'}" /></strong>
                                    • Phụ trách: <strong class="text-success"><c:out value="${activeTicket.assignedStaffName}" /> (${activeTicket.assignedStaffCode})</strong>
                                </div>
                            </div>

                            <!-- NÚT KẾT THÚC PHIÊN CHAT (ĐỒNG BỘ ĐÓNG BÊN KHÁCH) -->
                            <c:if test="${!isClosed}">
                                <form action="${ctx}/support/desk" method="post" class="m-0"
                                      data-confirm-title="Kết thúc phiên hỗ trợ?"
                                      data-confirm-msg="Khi kết thúc phiên, khung chat phía khách hàng sẽ ngừng nhắn tin và đóng phiên ngay lập tức."
                                      data-confirm-btn="Kết thúc phiên ngay"
                                      data-confirm-tone="danger">
                                    <input type="hidden" name="action" value="closeTicket">
                                    <input type="hidden" name="ticketCode" value="${activeTicket.ticketCode}">
                                    <c:if test="${viewAll}"><input type="hidden" name="scope" value="all"></c:if>
                                    <button type="submit" class="btn btn-danger btn-sm px-3">
                                        <i class="ri-stop-circle-line me-1"></i>Kết thúc phiên chat
                                    </button>
                                </form>
                            </c:if>
                        </div>

                        <div id="deskChatList" class="flex-grow-1 p-3 rounded-3 mb-3 d-flex flex-column gap-2"
                             style="background: var(--eco-bg); max-height: 390px; overflow-y: auto;">
                            <c:forEach var="m" items="${messages}">
                                <c:choose>
                                    <c:when test="${m.senderRole == 'SYSTEM'}">
                                        <div class="text-center small text-secondary py-1"><c:out value="${m.message}" /></div>
                                    </c:when>
                                    <c:when test="${m.senderRole == 'SUPPORT'}">
                                        <div class="align-self-end text-white px-3 py-2 rounded-3 small" style="background: var(--eco-primary); max-width: 78%;">
                                            <div class="fw-bold" style="font-size: 0.72rem; opacity: 0.9;"><c:out value="${m.senderName}" /> • ${m.createdAt}</div>
                                            <div><c:out value="${m.message}" /></div>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="align-self-start bg-white border px-3 py-2 rounded-3 small" style="max-width: 78%;">
                                            <div class="fw-bold text-dark" style="font-size: 0.72rem;"><c:out value="${m.senderName}" /> • ${m.createdAt}</div>
                                            <div><c:out value="${m.message}" /></div>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </div>

                        <c:choose>
                            <c:when test="${isClosed}">
                                <div class="alert alert-secondary py-2 px-3 small text-center mb-0 rounded-3">
                                    <i class="ri-lock-2-line me-1"></i>Phiên hỗ trợ này đã kết thúc. Không thể gửi thêm tin nhắn.
                                </div>
                            </c:when>
                            <c:otherwise>
                                <form id="deskChatForm" class="d-flex gap-2"
                                      data-ticket="${activeTicket.ticketCode}"
                                      data-staff-name="<c:out value='${staff.fullName}' />">
                                    <input type="text" id="deskReplyInput" class="form-control"
                                           placeholder="Nhập nội dung phản hồi cho khách hàng (gửi tức thì)..." required autocomplete="off">
                                    <button type="submit" class="btn btn-eco px-4">
                                        <i class="ri-send-plane-2-fill me-1"></i>Gửi
                                    </button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</main>

<c:if test="${activeTicket != null && !isClosed}">
<script>
    (function initDeskWebSocket() {
        const listEl = document.getElementById('deskChatList');
        const formEl = document.getElementById('deskChatForm');
        const inputEl = document.getElementById('deskReplyInput');
        const badgeEl = document.getElementById('wsStatusBadge');
        if (!listEl || !formEl) return;

        listEl.scrollTop = listEl.scrollHeight;

        const ticketCode = formEl.dataset.ticket;
        const staffName = formEl.dataset.staffName || 'Nhân viên CSKH';
        const ctxPath = '${ctx}';

        function escapeHtml(str) {
            return (str || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        }

        function setBadge(text, cls) {
            if (!badgeEl) return;
            badgeEl.textContent = text;
            badgeEl.className = 'badge rounded-pill ' + cls;
        }

        function appendDeskMessage(m) {
            const div = document.createElement('div');
            if (m.senderRole === 'SYSTEM') {
                div.className = 'text-center small text-secondary py-1';
                div.textContent = m.message;
            } else if (m.senderRole === 'SUPPORT') {
                div.className = 'align-self-end text-white px-3 py-2 rounded-3 small';
                div.style.cssText = 'background: var(--eco-primary); max-width: 78%;';
                div.innerHTML = '<div class="fw-bold" style="font-size:0.72rem;opacity:0.9;">'
                        + escapeHtml(m.senderName) + ' • ' + escapeHtml(m.createdAt)
                        + '</div><div>' + escapeHtml(m.message) + '</div>';
            } else {
                div.className = 'align-self-start bg-white border px-3 py-2 rounded-3 small';
                div.style.cssText = 'max-width: 78%;';
                div.innerHTML = '<div class="fw-bold text-dark" style="font-size:0.72rem;">'
                        + escapeHtml(m.senderName) + ' • ' + escapeHtml(m.createdAt)
                        + '</div><div>' + escapeHtml(m.message) + '</div>';
            }
            listEl.appendChild(div);
            listEl.scrollTop = listEl.scrollHeight;
        }

        let ws = null;
        function connectWs() {
            const proto = window.location.protocol === 'https:' ? 'wss://' : 'ws://';
            ws = new WebSocket(proto + window.location.host + ctxPath + '/ws/support/' + encodeURIComponent(ticketCode));

            ws.onopen = function () { setBadge('Realtime • Đã kết nối', 'bg-success-subtle text-success'); };
            ws.onmessage = function (event) {
                try {
                    const m = JSON.parse(event.data);
                    if (m.event === 'SESSION_CLOSED') {
                        window.location.reload();
                        return;
                    }
                    if (m.senderRole) appendDeskMessage(m);
                } catch (e) {}
            };
            ws.onerror = function () { setBadge('Lỗi kết nối', 'bg-danger-subtle text-danger'); };
            ws.onclose = function () {
                setBadge('Đang nối lại...', 'bg-warning-subtle text-warning-emphasis');
                setTimeout(connectWs, 2500);
            };
        }

        formEl.addEventListener('submit', function (e) {
            e.preventDefault();
            const text = inputEl.value.trim();
            if (!text) return;
            if (ws && ws.readyState === WebSocket.OPEN) {
                ws.send('SUPPORT|||' + staffName + '|||' + text);
                inputEl.value = '';
                inputEl.focus();
            }
        });

        connectWs();
    })();
</script>
</c:if>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />