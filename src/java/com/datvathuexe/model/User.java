package com.datvathuexe.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class User {
    private int id;
    private String staffCode;      // Mã nhân viên riêng (OP-001, SA-001, CS-001)
    private String fullName;
    private String phone;
    private String email;
    private String passwordHash;
    private String role;           // CUSTOMER, DRIVER, OWNER, OPERATOR, ADMIN, SUPPORT
    private String approvalStatus; // APPROVED, PENDING_APPROVAL, REJECTED, SUSPENDED
    private boolean phoneVerified;

    private String idNumber;
    private String licenseNumber;
    private String licenseClass;
    private String licenseExpiry;
    private String licenseStatus = "UNVERIFIED"; // UNVERIFIED, PENDING_VERIFY, VERIFIED, REJECTED
    private String operatingArea;
    private String vehicleInfo;
    private String createdAt;

    public User() {
        this.createdAt = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getStaffCode() { return staffCode; }
    public void setStaffCode(String staffCode) { this.staffCode = staffCode; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getApprovalStatus() { return approvalStatus; }
    public void setApprovalStatus(String approvalStatus) { this.approvalStatus = approvalStatus; }

    public boolean isPhoneVerified() { return phoneVerified; }
    public void setPhoneVerified(boolean phoneVerified) { this.phoneVerified = phoneVerified; }

    public String getIdNumber() { return idNumber; }
    public void setIdNumber(String idNumber) { this.idNumber = idNumber; }

    public String getLicenseNumber() { return licenseNumber; }
    public void setLicenseNumber(String licenseNumber) { this.licenseNumber = licenseNumber; }

    public String getLicenseClass() { return licenseClass; }
    public void setLicenseClass(String licenseClass) { this.licenseClass = licenseClass; }

    public String getLicenseExpiry() { return licenseExpiry; }
    public void setLicenseExpiry(String licenseExpiry) { this.licenseExpiry = licenseExpiry; }

    public String getLicenseStatus() { return licenseStatus; }
    public void setLicenseStatus(String licenseStatus) { this.licenseStatus = licenseStatus; }

    public boolean isLicenseVerified() {
        return "VERIFIED".equals(licenseStatus);
    }

    public String getLicenseStatusLabel() {
        if ("VERIFIED".equals(licenseStatus)) return "Đã xác minh GPLX";
        if ("PENDING_VERIFY".equals(licenseStatus)) return "Chờ xác minh GPLX";
        if ("REJECTED".equals(licenseStatus)) return "GPLX cần cập nhật lại";
        return "Chưa cập nhật GPLX";
    }
    private boolean online = true;

    public boolean isOnline() { return online; }
    public void setOnline(boolean online) { this.online = online; }

    public String getOperatingArea() { return operatingArea; }
    public void setOperatingArea(String operatingArea) { this.operatingArea = operatingArea; }

    public String getVehicleInfo() { return vehicleInfo; }
    public void setVehicleInfo(String vehicleInfo) { this.vehicleInfo = vehicleInfo; }

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }
}