<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Xác thực mã OTP - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-5 flex-grow-1">
    <div class="row justify-content-center">
        <div class="col-md-7 col-lg-5">
            <div class="auth-card-clean p-4 p-md-5 bg-white text-center">
                <div class="otp-icon-circle mx-auto mb-3">
                    <i class="ri-shield-keyhole-line fs-2"></i>
                </div>

                <span class="eco-pill mb-2"><c:out value="${roleLabel}" /></span>
                <h4 class="fw-bold mb-2" style="color: var(--eco-dark);">Xác thực số điện thoại</h4>
                <p class="text-secondary small mb-4">
                    Mã OTP gồm 6 chữ số đã được gửi tới số <strong class="text-dark"><c:out value="${maskedPhone}" /></strong>.<br>
                    Mã có hiệu lực trong vòng <strong>2 phút</strong>.
                </p>

                <c:if test="${not empty error}">
                    <div class="alert alert-danger py-2 px-3 small text-start d-flex align-items-center gap-2 rounded-3 mb-3">
                        <i class="ri-error-warning-fill fs-5"></i>
                        <span><c:out value="${error}" /></span>
                    </div>
                </c:if>

                <div id="resendFeedback" class="small mb-3"></div>

                <form action="${ctx}/register/verify-otp" method="post" class="d-grid gap-3">
                    <div class="eco-input-group">
                        <input type="text" name="otpCode" id="otpCodeInput"
                               class="form-control text-center fw-bold otp-big-input"
                               placeholder="• • • • • •" maxlength="6" inputmode="numeric"
                               autocomplete="one-time-code" autofocus required>
                    </div>

                    <button type="submit" class="btn btn-eco w-100 py-2" style="height: 46px;">
                        <c:choose>
                            <c:when test="${roleCode == 'CUSTOMER'}">Xác nhận &amp; Kích hoạt tài khoản</c:when>
                            <c:otherwise>Xác nhận &amp; Vào trang chờ duyệt</c:otherwise>
                        </c:choose>
                    </button>
                </form>

                <div class="mt-4 pt-3 border-top d-flex flex-column gap-2 small" style="border-color: var(--border-soft) !important;">
                    <div>
                        Chưa nhận được mã?
                        <button type="button" id="resendBtn" class="btn btn-link btn-sm p-0 fw-semibold text-success text-decoration-none">
                            Gửi lại mã
                        </button>
                    </div>
                    <div>
                        <a href="${ctx}${backUrl}" class="text-secondary text-decoration-none">
                            <i class="ri-arrow-left-line me-1"></i>Quay lại thay đổi số điện thoại
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<!-- HỘP GIẢ LẬP TIN NHẮN SMS OTP (CHẾ ĐỘ DEMO - XÓA KHI TÍCH HỢP SMS THẬT) -->
<c:if test="${not empty sessionScope.REG_OTP_CODE}">
    <div id="demoSmsToast" class="demo-sms-toast">
        <div class="d-flex justify-content-between align-items-center mb-1">
            <span class="fw-bold small text-success"><i class="ri-message-3-fill me-1"></i>SMS Demo • XanhDi</span>
            <button type="button" class="btn-close btn-close-sm" onclick="document.getElementById('demoSmsToast').classList.add('d-none')"></button>
        </div>
        <div class="small text-dark mb-2">
            Mã xác thực OTP gửi tới <strong><c:out value="${maskedPhone}" /></strong>:
            <div class="fs-4 fw-bold text-success mt-1" id="demoOtpValue"><c:out value="${sessionScope.REG_OTP_CODE}" /></div>
        </div>
        <button type="button" id="autoFillOtpBtn" class="btn btn-eco btn-sm w-100 py-1">Điền nhanh mã này</button>
    </div>
</c:if>

<script>
    (function initOtpPage() {
        const otpInput = document.getElementById('otpCodeInput');
        const resendBtn = document.getElementById('resendBtn');
        const feedback = document.getElementById('resendFeedback');
        const demoOtpValue = document.getElementById('demoOtpValue');
        const demoToast = document.getElementById('demoSmsToast');
        const autoFillBtn = document.getElementById('autoFillOtpBtn');

        // Chỉ cho nhập chữ số
        otpInput.addEventListener('input', () => {
            otpInput.value = otpInput.value.replace(/\D/g, '').slice(0, 6);
        });

        if (autoFillBtn && demoOtpValue) {
            autoFillBtn.addEventListener('click', () => {
                otpInput.value = demoOtpValue.textContent.trim();
                otpInput.focus();
            });
        }

        // Đếm ngược nút Gửi lại mã
        let waitSec = Number('${cooldownSec}') || 0;
        let timer = null;

        function startTimer(sec) {
            waitSec = sec;
            clearInterval(timer);
            if (waitSec <= 0) {
                resendBtn.disabled = false;
                resendBtn.textContent = 'Gửi lại mã';
                return;
            }
            resendBtn.disabled = true;
            resendBtn.textContent = 'Gửi lại sau (' + waitSec + 's)';
            timer = setInterval(() => {
                waitSec--;
                if (waitSec <= 0) {
                    clearInterval(timer);
                    resendBtn.disabled = false;
                    resendBtn.textContent = 'Gửi lại mã';
                } else {
                    resendBtn.textContent = 'Gửi lại sau (' + waitSec + 's)';
                }
            }, 1000);
        }

        startTimer(waitSec);

        resendBtn.addEventListener('click', async () => {
            resendBtn.disabled = true;
            resendBtn.textContent = 'Đang gửi...';
            try {
                const res = await fetch('${ctx}/register/resend-otp', { method: 'POST' });
                const data = await res.json();
                if (data.ok) {
                    feedback.className = 'small mb-3 text-success';
                    feedback.textContent = data.message;
                    if (data.demoOtp && demoOtpValue && demoToast) {
                        demoOtpValue.textContent = data.demoOtp;
                        demoToast.classList.remove('d-none');
                    }
                    startTimer(60);
                } else {
                    feedback.className = 'small mb-3 text-danger';
                    feedback.textContent = data.message;
                    startTimer(5);
                }
            } catch (e) {
                feedback.className = 'small mb-3 text-danger';
                feedback.textContent = 'Lỗi kết nối, vui lòng thử lại.';
                resendBtn.disabled = false;
                resendBtn.textContent = 'Gửi lại mã';
            }
        });
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />