package com.datvathuexe.model;

public class SupportTicket {
    private String ticketCode;
    private Integer userId;
    private String customerName;
    private String customerPhone;
    private Integer assignedStaffId;
    private String assignedStaffCode;
    private String assignedStaffName;
    private String referenceCode;
    private String category;
    private String subject;
    private String content;
    private String status; // OPEN, IN_PROGRESS, RESOLVED, CLOSED
    private String staffReply;
    private String createdAt;
    private String updatedAt;

    public String getTicketCode() { return ticketCode; }
    public void setTicketCode(String ticketCode) { this.ticketCode = ticketCode; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public Integer getAssignedStaffId() { return assignedStaffId; }
    public void setAssignedStaffId(Integer assignedStaffId) { this.assignedStaffId = assignedStaffId; }

    public String getAssignedStaffCode() { return assignedStaffCode; }
    public void setAssignedStaffCode(String assignedStaffCode) { this.assignedStaffCode = assignedStaffCode; }

    public String getAssignedStaffName() { return assignedStaffName; }
    public void setAssignedStaffName(String assignedStaffName) { this.assignedStaffName = assignedStaffName; }

    public String getReferenceCode() { return referenceCode; }
    public void setReferenceCode(String referenceCode) { this.referenceCode = referenceCode; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public String getSubject() { return subject; }
    public void setSubject(String subject) { this.subject = subject; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getStaffReply() { return staffReply; }
    public void setStaffReply(String staffReply) { this.staffReply = staffReply; }

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }

    public String getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(String updatedAt) { this.updatedAt = updatedAt; }

    public String getStatusLabel() {
        if ("WAITING".equals(status)) return "Đang chờ hàng đợi";
        if ("IN_PROGRESS".equals(status)) return "Đang hỗ trợ";
        if ("RESOLVED".equals(status)) return "Đã giải quyết";
        if ("CLOSED".equals(status)) return "Đã kết thúc";
        return "Mới tiếp nhận";
    }
    
}