package com.datvathuexe.model;

import java.util.ArrayList;
import java.util.List;

public class DriverProfile {
    private int id;                 // Khớp userId tài xế
    private String fullName;        // Chỉ hiện sau khi đặt & tài xế xác nhận
    private String shortName;       // Chỉ hiện 1 tên trước khi đặt (VD: "Tài xế Hùng")
    private String phone;           // Ẩn hoàn toàn trước khi tài xế xác nhận
    private String vehicleName;
    private String vehicleClass;    // EV_4, EV_7, GAS_7
    private int seats;
    private String licensePlate;    // Ẩn giữa trước khi đặt (VD: 51K-***.68)
    private String provinceName;
    private String thumbnail;
    private int experienceYears;
    private int diligenceScore = 100; // Độ chuyên cần khởi tạo 100%
    private double avgRating = 5.0;   // Chất lượng khởi tạo 5.0 sao
    private int ratingCount = 12;
    private int completedTrips = 12;
    private String bio;
    private boolean online = true;    // true = Đang mở trên sàn 24/7; false = Tạm ẩn xe
    private List<String> galleryPhotos = new ArrayList<>();

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getShortName() { return shortName; }
    public void setShortName(String shortName) { this.shortName = shortName; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getVehicleName() { return vehicleName; }
    public void setVehicleName(String vehicleName) { this.vehicleName = vehicleName; }

    public String getVehicleClass() { return vehicleClass; }
    public void setVehicleClass(String vehicleClass) { this.vehicleClass = vehicleClass; }

    public int getSeats() { return seats; }
    public void setSeats(int seats) { this.seats = seats; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getProvinceName() { return provinceName; }
    public void setProvinceName(String provinceName) { this.provinceName = provinceName; }

    public String getThumbnail() { return thumbnail; }
    public void setThumbnail(String thumbnail) { this.thumbnail = thumbnail; }

    public int getExperienceYears() { return experienceYears; }
    public void setExperienceYears(int experienceYears) { this.experienceYears = experienceYears; }

    public int getDiligenceScore() { return diligenceScore; }
    public void setDiligenceScore(int diligenceScore) {
        this.diligenceScore = Math.max(0, Math.min(100, diligenceScore));
    }

    public double getAvgRating() { return Math.round(avgRating * 10.0) / 10.0; }
    public void setAvgRating(double avgRating) { this.avgRating = avgRating; }

    public int getRatingCount() { return ratingCount; }
    public void setRatingCount(int ratingCount) { this.ratingCount = ratingCount; }

    public int getCompletedTrips() { return completedTrips; }
    public void setCompletedTrips(int completedTrips) { this.completedTrips = completedTrips; }

    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }

    public boolean isOnline() { return online; }
    public void setOnline(boolean online) { this.online = online; }

    public boolean isAvailableOnMarket() {
        return online && !isSuspended();
    }

    public List<String> getGalleryPhotos() {
        if (galleryPhotos == null || galleryPhotos.isEmpty()) {
            List<String> fallback = new ArrayList<>();
            if (thumbnail != null && !thumbnail.trim().isEmpty()) {
                fallback.add(thumbnail.trim());
            }
            return fallback;
        }
        return galleryPhotos;
    }

    public void setGalleryPhotos(List<String> galleryPhotos) {
        this.galleryPhotos = (galleryPhotos != null) ? galleryPhotos : new ArrayList<>();
    }

    public String getMaskedPlate() {
        if (licensePlate == null || licensePlate.length() < 6) return "***-***";
        return licensePlate.substring(0, 4) + "***." + licensePlate.substring(licensePlate.length() - 2);
    }

    public String getVehicleClassLabel() {
        if ("EV_4".equals(vehicleClass)) return "Xe điện 4 chỗ (-15%)";
        if ("EV_7".equals(vehicleClass)) return "Xe điện 7 chỗ (-15%)";
        return "Xe xăng 7 chỗ";
    }

    public boolean isElectric() {
        return "EV_4".equals(vehicleClass) || "EV_7".equals(vehicleClass);
    }

    public boolean isElite() {
        return avgRating >= 4.8 && diligenceScore >= 95;
    }

    public boolean isWarning() {
        return diligenceScore < 80 && diligenceScore >= 60;
    }

    public boolean isSuspended() {
        return diligenceScore < 60;
    }
}